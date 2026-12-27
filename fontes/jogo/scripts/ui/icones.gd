class_name Icones
extends RefCounted
## Ícones do jogo, desenhados em linhas (SVG) e pintados na hora do uso.

const TRACOS := {
	"decorar": "<path d='M5 11V8.5A3.5 3.5 0 0 1 8.5 5h7A3.5 3.5 0 0 1 19 8.5V11'/><path d='M3 13a2 2 0 0 1 4 0v2h10v-2a2 2 0 0 1 4 0v4.5H3z'/><path d='M6 17.5V20M18 17.5V20'/>",
	"moradores": "<circle cx='9' cy='8' r='3.6'/><path d='M2.5 20c0-4 2.6-6 6.5-6s6.5 2 6.5 6'/><path d='M15.5 4.8a3.4 3.4 0 0 1 0 6.4M18 14.6c2.3.8 3.5 2.7 3.5 5.4'/>",
	"luz": "<circle cx='12' cy='12' r='4.2'/><path d='M12 2.5v2.4M12 19.1v2.4M2.5 12h2.4M19.1 12h2.4M5.3 5.3l1.7 1.7M17 17l1.7 1.7M5.3 18.7L7 17M17 7l1.7-1.7'/>",
	"musica": "<circle cx='7' cy='17.5' r='3'/><circle cx='17.5' cy='15.5' r='3'/><path d='M10 17.5V6l10.5-2v11.5'/>",
	"mesa": "<rect x='3' y='4' width='18' height='13' rx='2.5'/><path d='M9 21h6M12 17v4'/><path d='M8 12.5l4-2.2 4 2.2M12 10.3V8'/>",
	"ajustes": "<path d='M4 7h9M17 7h3M4 17h3M11 17h9'/><circle cx='15' cy='7' r='2.2'/><circle cx='9' cy='17' r='2.2'/>",
	"fechar": "<path d='M6 6l12 12M18 6L6 18'/>",
	"desfazer": "<path d='M8 5L4 9l4 4'/><path d='M4 9h9.5a5.5 5.5 0 0 1 0 11H9'/>",
	"refazer": "<path d='M16 5l4 4-4 4'/><path d='M20 9h-9.5a5.5 5.5 0 0 0 0 11H15'/>",
	"girar": "<path d='M19.5 12a7.5 7.5 0 1 1-2.4-5.5'/><path d='M19.8 3v4.5h-4.5'/>",
	"cor": "<path d='M12 3.5c3.6 4 5.8 7 5.8 10.2a5.8 5.8 0 0 1-11.6 0C6.2 10.5 8.4 7.5 12 3.5z'/><path d='M9.3 14.2a2.8 2.8 0 0 0 2.5 2.7'/>",
	"duplicar": "<rect x='8.5' y='8.5' width='11.5' height='11.5' rx='2.5'/><path d='M15.5 5.5A2 2 0 0 0 13.5 4H6a2 2 0 0 0-2 2v7.5a2 2 0 0 0 1.5 2'/>",
	"guardar": "<path d='M4 9.5h16V18a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2z'/><path d='M3 5h18v4.5H3zM9.5 13h5'/>",
	"tocar": "<path d='M7.5 4.8v14.4a.8.8 0 0 0 1.2.7l11.5-7.2a.8.8 0 0 0 0-1.4L8.7 4.1a.8.8 0 0 0-1.2.7z' fill='#fff' stroke='none'/>",
	"pausar": "<rect x='6' y='4.5' width='4.2' height='15' rx='1.3' fill='#fff' stroke='none'/><rect x='13.8' y='4.5' width='4.2' height='15' rx='1.3' fill='#fff' stroke='none'/>",
	"proxima": "<path d='M5 5.5v13a.7.7 0 0 0 1.1.6l9.2-6.5a.7.7 0 0 0 0-1.2L6.1 4.9A.7.7 0 0 0 5 5.5z' fill='#fff' stroke='none'/><path d='M18.5 5v14'/>",
	"anterior": "<path d='M19 5.5v13a.7.7 0 0 1-1.1.6l-9.2-6.5a.7.7 0 0 1 0-1.2l9.2-6.5a.7.7 0 0 1 1.1.6z' fill='#fff' stroke='none'/><path d='M5.5 5v14'/>",
	"aleatorio": "<path d='M3 7h3.5c2 0 3.3 1 4.3 2.5l2.4 4c1 1.5 2.3 2.5 4.3 2.5H21M3 17h3.5c1.7 0 2.9-.7 3.8-1.8M13.7 8.8C14.6 7.7 15.8 7 17.5 7H21'/><path d='M18.5 4.3L21.2 7l-2.7 2.7M18.5 14.3l2.7 2.7-2.7 2.7'/>",
	"repete": "<path d='M4 11V9.5A3.5 3.5 0 0 1 7.5 6H20M20 13v1.5a3.5 3.5 0 0 1-3.5 3.5H4'/><path d='M17 3l3 3-3 3M7 21l-3-3 3-3'/>",
	"repete_uma": "<path d='M4 11V9.5A3.5 3.5 0 0 1 7.5 6H20M20 13v1.5a3.5 3.5 0 0 1-3.5 3.5H4'/><path d='M17 3l3 3-3 3M7 21l-3-3 3-3M11 10.5l1.5-.8v4.6'/>",
	"volume": "<path d='M4 9.5v5h3.5L12 18.5v-13L7.5 9.5z'/><path d='M15.5 9a4.2 4.2 0 0 1 0 6M18 6.5a7.8 7.8 0 0 1 0 11'/>",
	"mudo": "<path d='M4 9.5v5h3.5L12 18.5v-13L7.5 9.5z'/><path d='M16 9.5l5 5M21 9.5l-5 5'/>",
	"mais": "<path d='M12 5v14M5 12h14'/>",
	"menos": "<path d='M5 12h14'/>",
	"dado": "<rect x='4' y='4' width='16' height='16' rx='4'/><circle cx='8.8' cy='8.8' r='1' fill='#fff'/><circle cx='15.2' cy='15.2' r='1' fill='#fff'/><circle cx='12' cy='12' r='1' fill='#fff'/>",
	"lampada": "<path d='M9 17.5c0-2.2-3-3.8-3-7.5a6 6 0 0 1 12 0c0 3.7-3 5.3-3 7.5z'/><path d='M10 21h4'/>",
	"sair": "<path d='M9 4H6a2 2 0 0 0-2 2v12a2 2 0 0 0 2 2h3M15 8l4 4-4 4M19 12H9.5'/>",
	"copiar": "<rect x='8.5' y='8.5' width='11.5' height='11.5' rx='2.5'/><path d='M15.5 5.5A2 2 0 0 0 13.5 4H6a2 2 0 0 0-2 2v7.5a2 2 0 0 0 1.5 2'/>",
	"abrir": "<path d='M13.5 4H20v6.5M20 4l-9 9'/><path d='M10 5H6a2 2 0 0 0-2 2v11a2 2 0 0 0 2 2h11a2 2 0 0 0 2-2v-4'/>",
	"lixo": "<path d='M4 7h16M9.5 7V4.5h5V7M6 7l1 11.5A1.7 1.7 0 0 0 8.7 20h6.6a1.7 1.7 0 0 0 1.7-1.5L18 7M10 11v5.5M14 11v5.5'/>",
	"centro": "<path d='M4 9V5.5A1.5 1.5 0 0 1 5.5 4H9M15 4h3.5A1.5 1.5 0 0 1 20 5.5V9M20 15v3.5a1.5 1.5 0 0 1-1.5 1.5H15M9 20H5.5A1.5 1.5 0 0 1 4 18.5V15'/><circle cx='12' cy='12' r='2.5'/>",
	"mover": "<path d='M12 3v18M3 12h18M9.5 5.5L12 3l2.5 2.5M9.5 18.5L12 21l2.5-2.5M5.5 9.5L3 12l2.5 2.5M18.5 9.5L21 12l-2.5 2.5'/>",
	"cheia": "<path d='M4 9V4h5M20 9V4h-5M4 15v5h5M20 15v5h-5'/>",
	"certo": "<path d='M5 12.5l4.5 4.5L19 7.5'/>",
	"aviso": "<path d='M12 4l9 15.5H3z'/><path d='M12 10v4.5M12 17v.1'/>",
	"desligar": "<path d='M12 3.5v8M7 6.5a7.5 7.5 0 1 0 10 0'/>",
	"casa": "<path d='M4 11l8-7 8 7v7.5a1.5 1.5 0 0 1-1.5 1.5h-13A1.5 1.5 0 0 1 4 18.5z'/><path d='M9.5 20v-6h5v6'/>",
	"relogio": "<circle cx='12' cy='12' r='8.5'/><path d='M12 7v5.2l3.5 2'/>",
	"pasta": "<path d='M3.5 7a2 2 0 0 1 2-2h4l2 2.5h7a2 2 0 0 1 2 2V17a2 2 0 0 1-2 2h-13a2 2 0 0 1-2-2z'/>",
	"vira": "<path d='M12 4v16'/><path d='M8.5 7L3.5 17h5zM15.5 7l5 10h-5z'/>",
	"limpo": "<circle cx='12' cy='12' r='4.5'/><path d='M12 2.5v2M12 19.5v2M2.5 12h2M19.5 12h2'/>",
	"chuva": "<path d='M7 14.5a4 4 0 0 1 .3-8 5.2 5.2 0 0 1 9.9 1.2 3.5 3.5 0 0 1 .3 6.8'/><path d='M8.5 17l-1 3M12.5 17l-1 3M16.5 17l-1 3'/>",
	"neve": "<path d='M12 3v18M4.2 7.5l15.6 9M19.8 7.5l-15.6 9M9.5 4.5L12 7l2.5-2.5M9.5 19.5L12 17l2.5 2.5'/>",
	"petalas": "<circle cx='12' cy='12' r='2.2'/><path d='M12 9.8c-3-3-2-6 0-6.3 2 .3 3 3.3 0 6.3M14.2 12c3-3 6-2 6.3 0-.3 2-3.3 3-6.3 0M12 14.2c3 3 2 6 0 6.3-2-.3-3-3.3 0-6.3M9.8 12c-3 3-6 2-6.3 0 .3-2 3.3-3 6.3 0'/>",
	"loja": "<path d='M5 8.5h14l1 10.5a1.6 1.6 0 0 1-1.6 1.8H5.6A1.6 1.6 0 0 1 4 19z'/><path d='M8.5 11V7a3.5 3.5 0 0 1 7 0v4'/>",
	"missoes": "<rect x='4.5' y='4' width='15' height='17' rx='2.5'/><path d='M9 4V2.8h6V4M8 10l1.3 1.3L11.5 9M8 16l1.3 1.3 2.2-2.3M14 10.5h2.5M14 16.5h2.5'/>",
	"jogos": "<path d='M7.5 7.5h9a5 5 0 0 1 4.9 4l1 4.6a2.6 2.6 0 0 1-4.6 2.2l-1.6-2H7.8l-1.6 2a2.6 2.6 0 0 1-4.6-2.2l1-4.6a5 5 0 0 1 4.9-4z'/><path d='M8 10.5v3.4M6.3 12.2h3.4'/><circle cx='15.2' cy='11.2' r='.9' fill='#fff'/><circle cx='17.4' cy='13.2' r='.9' fill='#fff'/>",
	"coracao": "<path d='M12 20S3.5 15 3.5 9.3A4.6 4.6 0 0 1 12 6.9a4.6 4.6 0 0 1 8.5 2.4C20.5 15 12 20 12 20z'/>",
	"coracao_cheio": "<path d='M12 20S3.5 15 3.5 9.3A4.6 4.6 0 0 1 12 6.9a4.6 4.6 0 0 1 8.5 2.4C20.5 15 12 20 12 20z' fill='#fff'/>",
	"balao": "<path d='M5 4.5h14A1.8 1.8 0 0 1 20.8 6.300v8A1.8 1.800 0 0 1 19 16.100h-7L7.500 20v-3.900H5a1.800 1.800 0 0 1-1.800-1.800v-8A1.800 1.800 0 0 1 5 4.500z'/><path d='M8 9h8M8 12h5'/>",
	"planta": "<path d='M12 20.500V11'/><path d='M12 13.500C7.500 13.500 5 11 5 6.500c4.500 0 7 2.500 7 7zM12 11c0-3.800 2.200-6 6.500-6 0 4.300-2.200 6.500-6.500 6.500'/><path d='M7.500 20.500h9'/>",
	"cofre": "<path d='M5 11.500C5 8.500 8 6.500 11.500 6.500h2L16.500 4.500v3a6 6 0 0 1 2.300 3h1.700v4.200h-2a6.500 6.500 0 0 1-2 2.300V20h-2.800v-1.800h-3.200V20H7.700v-2.900A6.300 6.300 0 0 1 5 11.500z'/><circle cx='15.500' cy='11' r='.8' fill='#fff'/><path d='M9.500 9.500h2.800'/>",
	"barraca": "<path d='M4 4.500h16l1.500 5a2.400 2.400 0 0 1-4.700.6 2.400 2.400 0 0 1-4.800 0 2.400 2.400 0 0 1-4.800 0 2.400 2.400 0 0 1-4.700-.6z'/><path d='M5 12.500V20h14v-7.500M5 16h14'/>",
	"lua": "<path d='M20 14.200A8.300 8.300 0 0 1 9.800 4 8.300 8.300 0 1 0 20 14.200z'/>",
	"memoria": "<rect x='3.500' y='5' width='9' height='13' rx='2'/><path d='M15 6.200l4.200 1a1.600 1.600 0 0 1 1.200 2l-2.300 9a1.600 1.600 0 0 1-2 1.200l-1.600-.4'/><circle cx='8' cy='11.500' r='1.800'/>",
	"caju": "<path d='M8 6.500h8l2.300 7a3.200 3.200 0 0 1-3 3.500H8.700a3.200 3.200 0 0 1-3-3.500z'/><path d='M8.700 17c0 2.500 1.200 4 3.800 4 1.700 0 3-1 3-2.700M12 6.500V4M12 4.500c1-1.800 2.500-2.200 4-2'/>",
	"caixas": "<rect x='4' y='12' width='8' height='8' rx='1.200'/><rect x='12' y='12' width='8' height='8' rx='1.200'/><rect x='8' y='4' width='8' height='8' rx='1.200'/><path d='M12 4v3M8 12v3M16 12v3'/>",
	"peixe": "<path d='M3 7.500c1.500 1.200 2.700 2.800 3.500 4.500-.8 1.700-2 3.300-3.500 4.500'/><path d='M6.500 12C8.500 8 11.500 6.500 14.500 6.500S20 8.500 21.500 12c-1.500 3.500-4 5.500-7 5.500S8.500 16 6.500 12z'/><circle cx='17' cy='11' r='.9' fill='#fff'/>",
	"estrela": "<path d='M12 3.500l2.600 5.400 5.900.8-4.300 4.100 1 5.900-5.200-2.800-5.200 2.800 1-5.900L3.500 9.700l5.900-.8z'/>",
	"estrela_cheia": "<path d='M12 3.500l2.600 5.400 5.900.8-4.300 4.100 1 5.900-5.200-2.800-5.200 2.800 1-5.900L3.500 9.700l5.900-.8z' fill='#fff'/>",
	"presente": "<rect x='4' y='10' width='16' height='10.500' rx='1.500'/><path d='M3 7h18v3.500H3zM12 7v13.500M12 7C9 7 7 6 7 4.500S10.500 2.500 12 7c1.500-4.500 5-4 5-2.500S15 7 12 7z'/>",
	"gota": "<path d='M12 3.500c3.600 4 5.800 7 5.800 10.200a5.800 5.800 0 0 1-11.600 0C6.200 10.500 8.400 7.500 12 3.500z'/>",
	"extrato": "<path d='M6 3.500h12v17l-2-1.500-2 1.500-2-1.500-2 1.500-2-1.500-2 1.500z'/><path d='M9 8h6M9 11.500h6M9 15h3.500'/>",
	"lista": "<path d='M8.500 6h12M8.500 12h12M8.500 18h12M4 6h.1M4 12h.1M4 18h.1'/>",
	"vagalumes": "<circle cx='7' cy='8' r='1.5' fill='#fff'/><circle cx='16.5' cy='6.5' r='1' fill='#fff'/><circle cx='13' cy='14' r='1.8' fill='#fff'/><circle cx='6' cy='17' r='1' fill='#fff'/><circle cx='18.5' cy='17.5' r='1.3' fill='#fff'/>",
}

static var _prontos := {}


static func tex(nome: String) -> Texture2D:
	if not _prontos.has(nome):
		var img := Image.new()
		var svg := "<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' width='24' height='24' fill='none' stroke='#fff' stroke-width='1.9' stroke-linecap='round' stroke-linejoin='round'>%s</svg>" % TRACOS.get(nome, "")
		if img.load_svg_from_string(svg, 4.0) == OK:
			img.generate_mipmaps()
			_prontos[nome] = ImageTexture.create_from_image(img)
		else:
			push_warning("ícone %s não abriu" % nome)
			return null
	return _prontos[nome]


## a moeda: florzinha de retalho com um botão no meio
static func fuxico() -> Texture2D:
	if not _prontos.has("*fuxico"):
		var p := ""
		for k in 8:
			var a := TAU * k / 8.0
			p += "<circle cx='%.2f' cy='%.2f' r='4.3' fill='%s' stroke='#8a3f3a' stroke-width='1.1'/>" % [12 + cos(a) * 6.6, 12 + sin(a) * 6.6, "#ffb36b" if k % 2 else "#ff9156"]
		p += "<circle cx='12' cy='12' r='8' fill='#ffa35e'/>"
		for k in 8:
			var a := TAU * (k + 0.5) / 8.0
			p += "<path d='M%.2f %.2fL%.2f %.2f' stroke='#d8693f' stroke-width='1' stroke-linecap='round'/>" % [12 + cos(a) * 4.6, 12 + sin(a) * 4.6, 12 + cos(a) * 8.2, 12 + sin(a) * 8.2]
		p += "<circle cx='12' cy='12' r='3.9' fill='#7fe0b0' stroke='#2f7a63' stroke-width='1.1'/><circle cx='10.7' cy='12' r='.75' fill='#2f7a63'/><circle cx='13.3' cy='12' r='.75' fill='#2f7a63'/>"
		var img := Image.new()
		img.load_svg_from_string("<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' width='24' height='24'>%s</svg>" % p, 5.0)
		img.generate_mipmaps()
		_prontos["*fuxico"] = ImageTexture.create_from_image(img)
	return _prontos["*fuxico"]


## bolinha lisa, para o pino das barras de arrastar
static func bola(lado: int, cor: Color) -> Texture2D:
	var img := Image.new()
	img.load_svg_from_string("<svg xmlns='http://www.w3.org/2000/svg' width='%d' height='%d'><circle cx='%f' cy='%f' r='%f' fill='#%s'/></svg>" % [lado, lado, lado / 2.0, lado / 2.0, lado / 2.0 - 0.5, cor.to_html(false)], 1.0)
	return ImageTexture.create_from_image(img)
