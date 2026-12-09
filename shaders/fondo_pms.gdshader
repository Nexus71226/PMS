shader_type canvas_item;

uniform vec4 color_oscuro : source_color = vec4(0.02, 0.10, 0.14, 1.0);
uniform vec4 color_claro : source_color = vec4(0.16, 0.45, 0.50, 1.0);
uniform vec4 color_puntos : source_color = vec4(0.45, 0.85, 0.88, 1.0);
uniform float celda = 9.0;
uniform float velocidad = 0.06;
uniform float intensidad_puntos : hint_range(0.0, 1.0) = 0.45;

void fragment() {
	vec2 uv = UV;
	float t = TIME * velocidad;
	float w = sin(uv.x * 3.2 + sin(uv.y * 4.0 + t * 2.0) * 1.6 + t) * 0.5 + 0.5;
	w = mix(w, sin((uv.x + uv.y * 0.7) * 5.0 - t * 1.4) * 0.5 + 0.5, 0.35);
	vec3 base = mix(color_oscuro.rgb, color_claro.rgb, smoothstep(0.05, 1.0, w * 0.75 + uv.x * 0.25));
	vec2 cel = mod(FRAGCOORD.xy, celda) - celda * 0.5;
	float r = celda * 0.5 * smoothstep(0.3, 1.0, w);
	float punto = 1.0 - smoothstep(r - 1.0, r, length(cel));
	COLOR = vec4(mix(base, color_puntos.rgb, punto * intensidad_puntos), 1.0);
}
