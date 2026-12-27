shader_type canvas_item;
// Chuva, neve, pétalas e vagalumes, em pixels do mesmo tamanho da arte.
uniform vec2 tela = vec2(1280.0, 720.0);
uniform float px = 3.0;
uniform int tipo = 0;
uniform float forca = 1.0;

float acaso(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

vec4 floco(vec2 p, float cel, float vel, float vento, float bal, float tam, vec4 cor, float sem) {
	vec2 q = p + vec2(-TIME * vento, -TIME * vel);
	vec2 i = floor(q / cel);
	vec2 f = q - i * cel;
	float a = acaso(i + sem);
	vec2 c = vec2(0.2 + 0.6 * a, 0.2 + 0.6 * acaso(i.yx + sem)) * cel;
	c.x += sin(TIME * (0.8 + a) + a * 30.0) * bal;
	vec2 d = abs(floor(f - c));
	if (a > 0.45 && d.x <= tam && d.y <= tam && d.x + d.y <= tam + 0.5) {
		return cor;
	}
	return vec4(0.0);
}

void fragment() {
	vec2 p = floor(UV * tela / px);
	vec4 c = vec4(0.0);
	if (tipo == 1) {
		for (int k = 0; k < 2; k++) {
			float col = p.x + floor(p.y * 0.25) + float(k) * 311.0;
			float a = acaso(vec2(col, float(k)));
			float y = p.y - TIME * (190.0 + 60.0 * a);
			float seg = floor(y / 46.0);
			if (acaso(vec2(col, seg)) > 0.955 && mod(y, 46.0) < 9.0) {
				c = vec4(0.78, 0.87, 1.0, 0.42 - 0.14 * float(k));
			}
		}
	} else if (tipo == 2) {
		c = floco(p, 34.0, 11.0, 3.0, 4.0, 1.0, vec4(1.0, 1.0, 1.0, 0.95), 1.0);
		c = max(c, floco(p, 22.0, 8.0, 2.0, 3.0, 0.0, vec4(0.92, 0.95, 1.0, 0.8), 5.0));
	} else if (tipo == 3) {
		c = floco(p, 58.0, 10.0, 9.0, 8.0, 1.0, vec4(1.0, 0.72, 0.82, 0.95), 2.0);
		vec4 b = floco(p, 40.0, 13.0, 12.0, 6.0, 0.0, vec4(0.96, 0.6, 0.74, 0.9), 9.0);
		c = b.a > 0.0 ? b : c;
	} else if (tipo == 4) {
		c = floco(p, 60.0, -2.0, 1.5, 10.0, 0.0, vec4(1.0, 0.95, 0.5, 1.0), 3.0);
		vec2 i = floor((p + vec2(-TIME * 1.5, TIME * 2.0)) / 60.0);
		c.a *= smoothstep(0.0, 0.7, sin(TIME * 1.6 + acaso(i) * 40.0));
	}
	COLOR = vec4(c.rgb, c.a * forca);
}
