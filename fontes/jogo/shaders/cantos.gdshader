shader_type canvas_item;
// Capa de disco com cantinhos arredondados.
uniform vec2 tam = vec2(64.0, 64.0);
uniform float raio = 8.0;

void fragment() {
	vec2 q = abs((UV - 0.5) * tam) - tam * 0.5 + raio;
	float d = length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - raio;
	COLOR = texture(TEXTURE, UV);
	COLOR.a *= clamp(0.5 - d / max(fwidth(d), 0.001), 0.0, 1.0);
}
