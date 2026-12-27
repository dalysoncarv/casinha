shader_type canvas_item;
// Sombras dos móveis: não passam da beirada do piso.
uniform float n = 20.0;
varying vec2 p;

void vertex() {
	p = VERTEX;
}

void fragment() {
	vec2 c = vec2(p.x / 16.0 + p.y / 8.0, p.y / 8.0 - p.x / 16.0);
	if (c.x < 0.0 || c.y < 0.0 || c.x > n || c.y > n) {
		discard;
	}
	COLOR = vec4(0.13, 0.08, 0.3, texture(TEXTURE, UV).a * 0.3);
}
