shader_type canvas_item;
// Móveis, piso e paredes: troca a cor da peça, acende o que brilha, pinta o céu nas janelas e aplica a luz da sala.
// A cor passada no desenho (modulate do draw) leva a cor escolhida (rgb) e se está aceso (a).

uniform sampler2D dados : filter_nearest;
uniform sampler2D luz : filter_linear, repeat_disable;
uniform float ganho = 1.6;
uniform vec3 ceu_topo : source_color = vec3(0.4, 0.7, 0.95);
uniform vec3 ceu_base : source_color = vec3(0.8, 0.9, 1.0);
uniform float estrelas = 0.0;
uniform int clima = 0;
varying vec4 info;
varying vec2 lugar;

void vertex() {
	info = COLOR;
	COLOR = vec4(1.0);
	lugar = VERTEX;
}

vec3 rampa(vec3 cor, float s) {
	float esc = clamp(-s, 0.0, 4.0) * 0.15;
	float cla = clamp(s, 0.0, 4.0) * 0.13;
	float m = (cor.r + cor.g + cor.b) / 3.0 * 1.3;
	vec3 c = cor * (1.0 - esc * 0.92) + (vec3(0.169, 0.122, 0.361) * m - cor * 0.35) * clamp(esc, 0.0, 1.0) * 0.55;
	return clamp(c + (vec3(1.0, 0.941, 0.812) - c) * cla, 0.0, 1.0);
}

float acaso(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
	vec4 t = texture(TEXTURE, UV);
	vec4 d = texture(dados, UV);
	if (d.r > 0.5) {
		t.rgb = rampa(info.rgb, t.r * 8.0 - 4.0);
	}
	float brilho = d.g;
	if (d.b > 0.5) {
		// vidro da janela: o céu lá fora, com risquinho de reflexo
		vec2 p = floor(lugar);
		float claro = dot(t.rgb, vec3(0.333));
		vec3 c = mix(ceu_topo, ceu_base, clamp((p.y + 60.0) / 70.0 + (mod(p.x + p.y, 2.0) - 0.5) * 0.08, 0.0, 1.0));
		if (estrelas > 0.0 && acaso(p) > 0.985) {
			c = mix(c, vec3(1.0, 0.97, 0.85), estrelas * (0.5 + 0.5 * sin(TIME * 2.0 + acaso(p.yx) * 20.0)));
		}
		if (clima == 1 && acaso(vec2(p.x, floor(p.y / 5.0 - TIME * 14.0))) > 0.9) {
			c = mix(c, vec3(0.8, 0.88, 1.0), 0.45);
		}
		if (clima == 2 && acaso(vec2(p.x, floor(p.y - TIME * 7.0 + 9.0 * acaso(p.xx)))) > 0.965) {
			c = vec3(1.0);
		}
		if (mod(p.x - p.y, 23.0) < 3.0) {
			c += 0.07;
		}
		t.rgb = c * (0.86 + 0.2 * claro);
		brilho = 0.8;
	}
	float aceso = info.a;
	vec3 l = texture(luz, SCREEN_UV).rgb * ganho;
	t.rgb *= mix(1.0, mix(0.3, 1.0, aceso), step(0.3, d.g));
	t.rgb *= mix(l, vec3(1.04), brilho * (d.b > 0.5 ? 1.0 : aceso));
	// onde a luz passa do branco, encosta de mansinho em vez de estourar
	vec3 alto = max(t.rgb - 0.78, 0.0);
	t.rgb = min(t.rgb, 0.78) + 0.22 * (1.0 - exp(-alto / 0.22));
	COLOR = t;
}
