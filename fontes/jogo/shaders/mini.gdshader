shader_type canvas_item;
// Miniaturas dos painéis: troca a cor da peça, sem a luz da sala.
uniform sampler2D dados : filter_nearest;
varying vec4 info;

void vertex() {
	info = COLOR;
	COLOR = vec4(1.0);
}

vec3 rampa(vec3 cor, float s) {
	float esc = clamp(-s, 0.0, 4.0) * 0.15;
	float cla = clamp(s, 0.0, 4.0) * 0.13;
	float m = (cor.r + cor.g + cor.b) / 3.0 * 1.3;
	vec3 c = cor * (1.0 - esc * 0.92) + (vec3(0.169, 0.122, 0.361) * m - cor * 0.35) * clamp(esc, 0.0, 1.0) * 0.55;
	return clamp(c + (vec3(1.0, 0.941, 0.812) - c) * cla, 0.0, 1.0);
}

void fragment() {
	vec4 t = texture(TEXTURE, UV);
	vec4 d = texture(dados, UV);
	if (d.r > 0.5) {
		t.rgb = rampa(info.rgb, t.r * 8.0 - 4.0);
	}
	if (d.b > 0.5) {
		t.rgb = vec3(0.62, 0.82, 0.95) * (0.86 + 0.2 * t.r);
	}
	COLOR = t;
}
