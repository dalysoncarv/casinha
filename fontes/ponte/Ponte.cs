// Ponte da Casinha: conversa com o aplicativo do Spotify aberto neste computador usando os controles de mídia do próprio Windows.
// Não usa internet, senha nem conta: só lê o que está tocando e aperta os mesmos botões que o teclado de mídia apertaria.
// Fala com o jogo por linhas de texto: comandos entram pela entrada padrão, o estado sai em JSON pela saída padrão.
using System;
using System.Collections.Concurrent;
using System.Collections.Generic;
using System.Diagnostics;
using System.Globalization;
using System.IO;
using System.Reflection;
using System.Runtime.InteropServices;
using System.Security.Cryptography;
using System.Text;
using System.Threading;
using Windows.Foundation;
using Windows.Media;
using Windows.Media.Control;
using Windows.Storage.Streams;

[assembly: AssemblyTitle("Casinha: música")]
[assembly: AssemblyProduct("Casinha")]
[assembly: AssemblyVersion("1.2.0.0")]

static class Ponte
{
    static string app = "Spotify";
    static int pai = 0;
    static readonly ConcurrentQueue<string> pedidos = new ConcurrentQueue<string>();
    static readonly AutoResetEvent acorda = new AutoResetEvent(false);
    static volatile bool fim = false;
    static StreamWriter sai;
    static GlobalSystemMediaTransportControlsSessionManager gerente;

    [MTAThread]
    static int Main(string[] args)
    {
        foreach (string a in args)
        {
            if (a.StartsWith("--app=")) app = a.Substring(6);
            if (a.StartsWith("--pai=")) int.TryParse(a.Substring(6), out pai);
        }
        sai = new StreamWriter(Console.OpenStandardOutput(), new UTF8Encoding(false));
        sai.NewLine = "\n";
        var le = new Thread(LePedidos);
        le.IsBackground = true;
        le.Start();
        Process jogo = null;
        try { if (pai > 0) jogo = Process.GetProcessById(pai); } catch { return 0; }

        while (!fim)
        {
            try
            {
                if (jogo != null && jogo.HasExited) break;
                string p;
                while (pedidos.TryDequeue(out p)) Faz(p);
                Olha();
            }
            catch (IOException) { break; }            // o jogo fechou
            catch (Exception) { gerente = null; }     // o Windows reiniciou os controles: pega de novo na próxima volta
            acorda.WaitOne(Agora() < depressaAte ? 120 : 400);
        }
        return 0;
    }

    static void LePedidos()
    {
        var entra = new StreamReader(Console.OpenStandardInput(), new UTF8Encoding(false));
        try
        {
            string l;
            while ((l = entra.ReadLine()) != null)
            {
                pedidos.Enqueue(l.Trim());
                acorda.Set();
            }
        }
        catch { }
        fim = true;
        acorda.Set();
    }

    static long Agora() { return Stopwatch.GetTimestamp() * 1000 / Stopwatch.Frequency; }

    static T Espera<T>(IAsyncOperation<T> op)
    {
        long ate = Agora() + 4000;
        while (((IAsyncInfo)op).Status == AsyncStatus.Started)
        {
            if (Agora() > ate) throw new TimeoutException();
            Thread.Sleep(2);
        }
        return op.GetResults();
    }

    // ------------------------------------------------------------ ler
    static long depressaAte = 0, forcaEm = 0, capaAte = 0, volumeEm = 0, progEm = 0;
    static string ultimo = "", musica = "", capa = "";
    static double prog = 0;
    static bool tocava = false;
    static int vol = -1;

    static GlobalSystemMediaTransportControlsSession Sessao()
    {
        if (gerente == null) gerente = Espera(GlobalSystemMediaTransportControlsSessionManager.RequestAsync());
        if (app == "*")
        {
            // qualquer tocador: primeiro o que o Windows considera o atual, se estiver tocando; senão, outro que esteja
            var atual = gerente.GetCurrentSession();
            if (atual != null && Tocando(atual)) return atual;
            foreach (var s in gerente.GetSessions()) if (Tocando(s)) return s;
            return atual;
        }
        foreach (var s in gerente.GetSessions())
            if (s.SourceAppUserModelId.IndexOf(app, StringComparison.OrdinalIgnoreCase) >= 0) return s;
        return null;
    }

    static bool Tocando(GlobalSystemMediaTransportControlsSession s)
    {
        var i = s.GetPlaybackInfo();
        return i != null && i.PlaybackStatus == GlobalSystemMediaTransportControlsSessionPlaybackStatus.Playing;
    }

    static HashSet<uint> Programa(out IntPtr janela)
    {
        var ids = new HashSet<uint>();
        janela = IntPtr.Zero;
        if (app == "*") return ids;            // de qualquer tocador só se lê e se aperta botão; o volume fica com ele
        foreach (Process p in Process.GetProcessesByName(app))
        {
            ids.Add((uint)p.Id);
            try { if (p.MainWindowHandle != IntPtr.Zero) janela = p.MainWindowHandle; } catch { }
            p.Dispose();
        }
        return ids;
    }

    static void Olha()
    {
        long t = Agora();
        IntPtr janela;
        var s = Sessao();
        var ids = Programa(out janela);
        if (t >= volumeEm)
        {
            volumeEm = t + 1500;
            vol = Volume.Le(ids);
        }
        var j = new StringBuilder();
        double p = 0;
        bool toca = false;
        j.Append("{\"t\":\"estado\",\"aberto\":").Append(Sim(s != null || ids.Count > 0));
        if (s != null)
        {
            var i = s.GetPlaybackInfo();
            var m = Espera(s.TryGetMediaPropertiesAsync());
            var l = s.GetTimelineProperties();
            var c = i.Controls;
            toca = i.PlaybackStatus == GlobalSystemMediaTransportControlsSessionPlaybackStatus.Playing;
            double dur = (l.EndTime - l.StartTime).TotalMilliseconds;
            p = (l.Position - l.StartTime).TotalMilliseconds;
            if (toca && l.LastUpdatedTime.Year > 2000) p += Math.Max(0, (DateTimeOffset.Now - l.LastUpdatedTime).TotalMilliseconds);
            p = Math.Max(0, Math.Min(p, dur));
            string qual = m.Title + "\n" + m.Artist + "\n" + m.AlbumTitle;
            if (qual != musica)
            {
                musica = qual;
                capaAte = t + 4000;        // a capa costuma chegar um pouco depois do nome
            }
            if (t < capaAte || capa == "") LeCapa(m);
            j.Append(",\"nome\":").Append(Texto(m.Title)).Append(",\"artista\":").Append(Texto(m.Artist)).Append(",\"album\":").Append(Texto(m.AlbumTitle));
            j.Append(",\"tocando\":").Append(Sim(toca)).Append(",\"dur\":").Append(((long)dur).ToString(CultureInfo.InvariantCulture));
            j.Append(",\"capa\":").Append(Texto(capa));
            j.Append(",\"aleatorio\":").Append(Sim(i.IsShuffleActive == true));
            string r = i.AutoRepeatMode == MediaPlaybackAutoRepeatMode.Track ? "track" : (i.AutoRepeatMode == MediaPlaybackAutoRepeatMode.List ? "context" : "off");
            j.Append(",\"repete\":\"").Append(r).Append("\"");
            j.Append(",\"pode\":{\"proxima\":").Append(Sim(c.IsNextEnabled)).Append(",\"anterior\":").Append(Sim(c.IsPreviousEnabled));
            j.Append(",\"posicao\":").Append(Sim(c.IsPlaybackPositionEnabled)).Append(",\"aleatorio\":").Append(Sim(c.IsShuffleEnabled)).Append(",\"repete\":").Append(Sim(c.IsRepeatEnabled)).Append("}");
        }
        else { musica = ""; capa = ""; }
        j.Append(",\"volume\":").Append(vol);
        string novo = j.ToString();
        double esperado = prog + (tocava ? t - progEm : 0);
        bool pulou = s != null && Math.Abs(p - esperado) > 1200;
        if (novo != ultimo || pulou || (forcaEm > 0 && t >= forcaEm))
        {
            ultimo = novo;
            forcaEm = 0;
            prog = p; progEm = t; tocava = toca;
            Manda(novo + ",\"prog\":" + ((long)p).ToString(CultureInfo.InvariantCulture) + "}");
        }
    }

    static void LeCapa(GlobalSystemMediaTransportControlsSessionMediaProperties m)
    {
        if (m.Thumbnail == null) { if (Agora() > capaAte - 1500) capa = "nenhuma"; return; }
        byte[] b;
        using (var r = Espera(m.Thumbnail.OpenReadAsync()))
        using (var e = new DataReader(r.GetInputStreamAt(0)))
        {
            uint n = (uint)Math.Min(r.Size, 4000000UL);
            Espera(e.LoadAsync(n));
            b = new byte[e.UnconsumedBufferLength];
            e.ReadBytes(b);
        }
        if (b.Length == 0) return;
        string id;
        using (var md = MD5.Create()) id = BitConverter.ToString(md.ComputeHash(b)).Replace("-", "").ToLowerInvariant();
        if (id == capa) return;
        capa = id;
        Manda("{\"t\":\"capa\",\"id\":\"" + id + "\",\"dados\":\"" + Convert.ToBase64String(b) + "\"}");
    }

    // ------------------------------------------------------------ mandar
    static void Faz(string p)
    {
        string[] q = p.Split(' ');
        if (q[0] == "") return;
        if (q[0] == "sair") { fim = true; return; }
        long n = 0;
        if (q.Length > 1) long.TryParse(q[1], NumberStyles.Integer, CultureInfo.InvariantCulture, out n);
        bool ok = false;
        try
        {
            IntPtr janela;
            var ids = Programa(out janela);
            if (q[0] == "volume")
            {
                ok = Volume.Poe(ids, (int)Math.Max(0, Math.Min(100, n)));
                if (ok) vol = (int)n;
                volumeEm = Agora() + 1500;
            }
            else
            {
                var s = Sessao();
                if (s == null)
                {
                    // aberto, mas ainda sem música: aperta o "tocar" na janela dele
                    if (q[0] == "tocar" && janela != IntPtr.Zero) ok = PostMessage(janela, 0x319, janela, (IntPtr)(46 << 16));
                }
                else switch (q[0])
                {
                    case "tocar": ok = Espera(s.TryPlayAsync()); break;
                    case "pausar": ok = Espera(s.TryPauseAsync()); break;
                    case "proxima": ok = Espera(s.TrySkipNextAsync()); break;
                    case "anterior": ok = Espera(s.TrySkipPreviousAsync()); break;
                    case "ir": ok = Espera(s.TryChangePlaybackPositionAsync(n * 10000)); break;
                    case "aleatorio": ok = Espera(s.TryChangeShuffleActiveAsync(n == 1)); break;
                    case "repete": ok = Espera(s.TryChangeAutoRepeatModeAsync(q[1] == "track" ? MediaPlaybackAutoRepeatMode.Track : (q[1] == "context" ? MediaPlaybackAutoRepeatMode.List : MediaPlaybackAutoRepeatMode.None))); break;
                }
            }
        }
        catch (IOException) { throw; }
        catch (Exception) { ok = false; }
        Manda("{\"t\":\"feito\",\"cmd\":" + Texto(q[0]) + ",\"ok\":" + Sim(ok) + "}");
        depressaAte = Agora() + 2000;
        forcaEm = Agora() + (ok ? 1500 : 50);      // confirma na tela o que valeu de verdade
    }

    [DllImport("user32.dll")]
    static extern bool PostMessage(IntPtr h, uint msg, IntPtr w, IntPtr l);

    static void Manda(string l) { sai.WriteLine(l); sai.Flush(); }

    static string Sim(bool b) { return b ? "true" : "false"; }

    static string Texto(string t)
    {
        var s = new StringBuilder("\"");
        foreach (char c in t ?? "")
        {
            if (c == '"' || c == '\\') s.Append('\\').Append(c);
            else if (c < 32) s.Append(' ');
            else s.Append(c);
        }
        return s.Append('"').ToString();
    }
}

// Volume só do programa da música, o mesmo do misturador de volume do Windows
static class Volume
{
    static Guid nada = Guid.Empty;

    static bool Cada(HashSet<uint> ids, Action<ISimpleAudioVolume> faz)
    {
        bool achou = false;
        if (ids.Count == 0) return false;
        var tudo = new List<object>();
        try
        {
            var en = (IMMDeviceEnumerator)new MMDeviceEnumerator();
            tudo.Add(en);
            IMMDeviceCollection lista;
            if (en.EnumAudioEndpoints(0, 1, out lista) != 0) return false;
            tudo.Add(lista);
            uint n;
            lista.GetCount(out n);
            for (uint k = 0; k < n; k++)
            {
                IMMDevice d;
                if (lista.Item(k, out d) != 0) continue;
                tudo.Add(d);
                Guid iid = typeof(IAudioSessionManager2).GUID;
                object o;
                if (d.Activate(ref iid, 23, IntPtr.Zero, out o) != 0) continue;
                tudo.Add(o);
                IAudioSessionEnumerator es;
                if (((IAudioSessionManager2)o).GetSessionEnumerator(out es) != 0) continue;
                tudo.Add(es);
                int m;
                es.GetCount(out m);
                for (int i = 0; i < m; i++)
                {
                    IAudioSessionControl2 c;
                    if (es.GetSession(i, out c) != 0) continue;
                    tudo.Add(c);
                    uint pid;
                    c.GetProcessId(out pid);
                    if (!ids.Contains(pid)) continue;
                    faz((ISimpleAudioVolume)c);
                    achou = true;
                }
            }
        }
        catch (Exception) { }
        finally { foreach (object o in tudo) if (o != null && Marshal.IsComObject(o)) Marshal.ReleaseComObject(o); }
        return achou;
    }

    public static int Le(HashSet<uint> ids)
    {
        float v = -1;
        bool ok = Cada(ids, delegate(ISimpleAudioVolume a) { float x; a.GetMasterVolume(out x); v = Math.Max(v, x); });
        return ok ? (int)Math.Round(v * 100) : -1;
    }

    public static bool Poe(HashSet<uint> ids, int v)
    {
        return Cada(ids, delegate(ISimpleAudioVolume a) { a.SetMasterVolume(v / 100f, ref nada); });
    }
}

[ComImport, Guid("BCDE0395-E52F-467C-8E3D-C4579291692E")]
class MMDeviceEnumerator { }

[ComImport, Guid("A95664D2-9614-4F35-A746-DE8DB63617E6"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface IMMDeviceEnumerator
{
    [PreserveSig] int EnumAudioEndpoints(int fluxo, int estado, out IMMDeviceCollection lista);
}

[ComImport, Guid("0BD7A1BE-7A1A-44DB-8397-CC5392387B5E"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface IMMDeviceCollection
{
    [PreserveSig] int GetCount(out uint n);
    [PreserveSig] int Item(uint k, out IMMDevice d);
}

[ComImport, Guid("D666063F-1587-4E43-81F1-B948E807363F"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface IMMDevice
{
    [PreserveSig] int Activate(ref Guid iid, int contexto, IntPtr p, [MarshalAs(UnmanagedType.IUnknown)] out object o);
}

[ComImport, Guid("77AA99A0-1BD6-484F-8BC7-2C654C9A9B6F"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface IAudioSessionManager2
{
    [PreserveSig] int NaoUsa1();
    [PreserveSig] int NaoUsa2();
    [PreserveSig] int GetSessionEnumerator(out IAudioSessionEnumerator e);
}

[ComImport, Guid("E2F5BB11-0570-40CA-ACDD-3AA01277DEE8"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface IAudioSessionEnumerator
{
    [PreserveSig] int GetCount(out int n);
    [PreserveSig] int GetSession(int k, out IAudioSessionControl2 c);
}

[ComImport, Guid("BFB7FF88-7239-4FC9-8FA2-07C950BE9C6D"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface IAudioSessionControl2
{
    [PreserveSig] int N1(); [PreserveSig] int N2(); [PreserveSig] int N3(); [PreserveSig] int N4(); [PreserveSig] int N5();
    [PreserveSig] int N6(); [PreserveSig] int N7(); [PreserveSig] int N8(); [PreserveSig] int N9();
    [PreserveSig] int N10(); [PreserveSig] int N11();
    [PreserveSig] int GetProcessId(out uint pid);
}

[ComImport, Guid("87CE5498-68D6-44E5-9215-6DA47EF883D8"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface ISimpleAudioVolume
{
    [PreserveSig] int SetMasterVolume(float v, ref Guid contexto);
    [PreserveSig] int GetMasterVolume(out float v);
}
