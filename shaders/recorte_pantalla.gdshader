shader_type canvas_item;

uniform sampler2D pantalla : hint_screen_texture, filter_linear;
uniform vec4 origen = vec4(0.0, 0.0, 1.0, 1.0);
uniform float brillo = 0.0;
uniform float radio = 0.04;

void fragment() {
	vec2 uv = origen.xy + UV * origen.zw;
	vec3 c = texture(pantalla, uv).rgb;
	float banda = smoothstep(0.12, 0.0, abs((UV.x + UV.y * 0.5) / 1.5 - brillo));
	c += vec3(0.5) * banda;
	vec2 q = abs(UV - 0.5) - (0.5 - radio);
	float d = length(max(q, vec2(0.0))) - radio;
	COLOR = vec4(c, 1.0 - smoothstep(-0.004, 0.0, d));
}
