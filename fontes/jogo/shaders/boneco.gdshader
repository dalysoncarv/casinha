shader_type canvas_item;
// Moradores: já vêm pintados, só recebem a luz da sala.
uniform sampler2D luz : filter_linear, repeat_disable;
uniform float ganho = 1.6;

void fragment() {
	vec4 t = texture(TEXTURE, UV);
	vec3 l = texture(luz, SCREEN_UV).rgb * ganho;
	COLOR = vec4(t.rgb * max(l, vec3(0.3, 0.28, 0.36)), t.a);
}
