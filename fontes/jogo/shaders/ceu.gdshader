shader_type canvas_item;
// Céu de fundo em pixels grandes: degradê pontilhado, estrelas, lua ou sol e nuvens passando.
uniform vec2 tela = vec2(1280.0, 720.0);
uniform float px = 3.0;
uniform vec3 topo : source_color;
uniform vec3 meio : source_color;
uniform vec3 base : source_color;
uniform vec3 nuvem : source_color;
uniform float nuvens = 0.5;
uniform float estrelas = 0.0;
uniform vec3 astro : source_color = vec3(1.0, 0.95, 0.8);
uniform vec2 astro_em = vec2(0.8, 0.2);
uniform float astro_r = 16.0;
uniform float lua = 0.0;

float acaso(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

float ruido(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(acaso(i), acaso(i + vec2(1.0, 0.0)), f.x), mix(acaso(i + vec2(0.0, 1.0)), acaso(i + vec2(1.0, 1.0)), f.x), f.y);
}

void fragment() {
	vec2 g = tela / px;
	vec2 p = floor(UV * g);
	float pont = (mod(p.x, 2.0) + 2.0 * mod(p.y, 2.0));
	pont = (pont == 0.0 ? 0.0 : pont == 3.0 ? 0.25 : pont == 1.0 ? 0.5 : 0.75);
	float y = p.y / g.y;
	float k = floor(y * 22.0 + pont) / 22.0;
	vec3 c = k < 0.55 ? mix(topo, meio, k / 0.55) : mix(meio, base, (k - 0.55) / 0.45);
	float e = acaso(p);
	if (e > 0.9975 && y < 0.8) {
		c += estrelas * (0.35 + 0.65 * abs(sin(TIME * (0.6 + e * 1000.0 - floor(e * 1000.0)) + e * 90.0))) * (1.0 - y);
	}
	vec2 a = p - floor(astro_em * g);
	float r = length(a);
	if (r < astro_r) {
		bool some = lua > 0.5 && length(a - vec2(astro_r * 0.42, -astro_r * 0.2)) < astro_r * 0.85;
		if (!some) {
			c = astro;
		}
	} else if (r < astro_r * 1.9) {
		c = mix(c, astro, 0.16 * step(pont, 1.0 - (r - astro_r) / (astro_r * 0.9)));
	}
	if (nuvens > 0.0) {
		vec2 q = vec2(p.x + floor(TIME * 1.6), p.y * 2.3);
		float n = ruido(q * 0.016) * 0.62 + ruido(q * 0.045 + 7.0) * 0.28 + ruido(q * 0.12) * 0.1;
		float faixa = 1.0 - abs(y - 0.42) * 1.25;
		float v = n * faixa;
		float corte = 1.0 - nuvens * 0.72;
		if (v > corte + 0.05) {
			c = mix(c, nuvem, 0.62);
		} else if (v > corte && pont < 0.4) {
			c = mix(c, nuvem, 0.5);
		} else if (v > corte - 0.03 && pont == 0.0) {
			c = mix(c, nuvem, 0.35);
		}
	}
	COLOR = vec4(c, 1.0);
}
