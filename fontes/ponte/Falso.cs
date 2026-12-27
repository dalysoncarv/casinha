// Tocador de mentira para os testes: aparece no Windows como um programa de música, sem fazer som nenhum.
// Comandos pela entrada padrão: musica nome|artista|album|ms, toca 0/1, proxima 0/1 (pode pular), some, volta, sair.
// Conta na saída padrão o que apertaram nele.
using System;
using System.IO;
using System.Text;
using System.Threading;
using Windows.Media;
using Windows.Media.Playback;
using Windows.Storage.Streams;

static class Falso
{
    static SystemMediaTransportControls c;
    static double pos = 51000, dur = 214000;
    static string nome = "Rua da Aurora (faixa de teste com um nome bem comprido)", artista = "Banda Inventada, Artista de Mentira", album = "Disco do Quintal";
    static int faixa = 1;
    static byte[][] capas = new byte[2][];

    static void Diz(string t) { lock (capas) { Console.Out.Write(t + "\n"); Console.Out.Flush(); } }

    static void Tempo()
    {
        var t = new SystemMediaTransportControlsTimelineProperties();
        t.StartTime = TimeSpan.Zero; t.MinSeekTime = TimeSpan.Zero;
        t.EndTime = TimeSpan.FromMilliseconds(dur); t.MaxSeekTime = t.EndTime;
        t.Position = TimeSpan.FromMilliseconds(pos);
        c.UpdateTimelineProperties(t);
    }

    static void Mostra()
    {
        var d = c.DisplayUpdater;
        d.ClearAll();
        d.Type = MediaPlaybackType.Music;
        d.MusicProperties.Title = nome; d.MusicProperties.Artist = artista; d.MusicProperties.AlbumTitle = album;
        byte[] b = capas[faixa % 2];
        if (b != null && artista != "")
        {
            var m = new InMemoryRandomAccessStream();
            var e = new DataWriter(m); e.WriteBytes(b); var o = e.StoreAsync(); while (((Windows.Foundation.IAsyncInfo)o).Status == Windows.Foundation.AsyncStatus.Started) Thread.Sleep(1); e.DetachStream();
            m.Seek(0);
            d.Thumbnail = RandomAccessStreamReference.CreateFromStream(m);
        }
        d.Update();
        Tempo();
    }

    [MTAThread]
    static int Main(string[] a)
    {
        Console.SetOut(new StreamWriter(Console.OpenStandardOutput(), new UTF8Encoding(false)));
        int vive = 90;
        for (int k = 0; k < a.Length; k++)
        {
            if (a[k].StartsWith("--vive=")) vive = int.Parse(a[k].Substring(7));
            else if (k < 2) capas[k] = File.ReadAllBytes(a[k]);
        }
        // som mudo em repetição, só para existir no misturador de volume do Windows
        var w = new MemoryStream(); var bw = new BinaryWriter(w); int n = 44100;
        bw.Write(Encoding.ASCII.GetBytes("RIFF")); bw.Write(36 + n * 2); bw.Write(Encoding.ASCII.GetBytes("WAVEfmt ")); bw.Write(16); bw.Write((short)1); bw.Write((short)1); bw.Write(44100); bw.Write(88200); bw.Write((short)2); bw.Write((short)16); bw.Write(Encoding.ASCII.GetBytes("data")); bw.Write(n * 2); bw.Write(new byte[n * 2]);
        w.Position = 0;
        new System.Media.SoundPlayer(w).PlayLooping();

        var p = new MediaPlayer();
        p.CommandManager.IsEnabled = false;
        c = p.SystemMediaTransportControls;
        c.IsPlayEnabled = c.IsPauseEnabled = c.IsNextEnabled = c.IsPreviousEnabled = true;
        c.ShuffleEnabled = false; c.AutoRepeatMode = MediaPlaybackAutoRepeatMode.None;
        c.PlaybackStatus = MediaPlaybackStatus.Playing;
        c.IsEnabled = true;
        c.ButtonPressed += delegate(SystemMediaTransportControls s, SystemMediaTransportControlsButtonPressedEventArgs e)
        {
            Diz("botao " + e.Button);
            if (e.Button == SystemMediaTransportControlsButton.Play) c.PlaybackStatus = MediaPlaybackStatus.Playing;
            if (e.Button == SystemMediaTransportControlsButton.Pause) c.PlaybackStatus = MediaPlaybackStatus.Paused;
            if (e.Button == SystemMediaTransportControlsButton.Next || e.Button == SystemMediaTransportControlsButton.Previous)
            {
                faixa += e.Button == SystemMediaTransportControlsButton.Next ? 1 : -1;
                nome = "Faixa " + faixa; artista = "Trio \"Sem Nome\" & Cia"; album = "Coração à Vela"; pos = 0; dur = 180000;
                Mostra();
            }
        };
        c.PlaybackPositionChangeRequested += delegate(SystemMediaTransportControls s, PlaybackPositionChangeRequestedEventArgs e) { pos = e.RequestedPlaybackPosition.TotalMilliseconds; Diz("posicao " + (long)pos); Tempo(); };
        c.ShuffleEnabledChangeRequested += delegate(SystemMediaTransportControls s, ShuffleEnabledChangeRequestedEventArgs e) { Diz("aleatorio " + e.RequestedShuffleEnabled); c.ShuffleEnabled = e.RequestedShuffleEnabled; };
        c.AutoRepeatModeChangeRequested += delegate(SystemMediaTransportControls s, AutoRepeatModeChangeRequestedEventArgs e) { Diz("repete " + e.RequestedAutoRepeatMode); c.AutoRepeatMode = e.RequestedAutoRepeatMode; };
        Mostra();
        Diz("pronto");
        new Timer(delegate { Environment.Exit(0); }, null, vive * 1000, Timeout.Infinite);
        var entra = new StreamReader(Console.OpenStandardInput(), new UTF8Encoding(false));
        string l;
        while ((l = entra.ReadLine()) != null)
        {
            string cmd = l.Split(' ')[0]; string resto = l.Length > cmd.Length ? l.Substring(cmd.Length + 1).Trim() : "";
            if (cmd == "sair") return 0;
            if (cmd == "some") c.IsEnabled = false;
            if (cmd == "volta") { c.IsEnabled = true; Mostra(); }
            if (cmd == "toca") c.PlaybackStatus = resto == "1" ? MediaPlaybackStatus.Playing : MediaPlaybackStatus.Paused;
            if (cmd == "proxima") c.IsNextEnabled = resto == "1";
            if (cmd == "musica") { var q = resto.Split('|'); nome = q[0]; artista = q[1]; album = q[2]; dur = double.Parse(q[3]); pos = 0; faixa++; Mostra(); }
            Diz("ok " + cmd);
        }
        Thread.Sleep(Timeout.Infinite);
        return 0;
    }
}
