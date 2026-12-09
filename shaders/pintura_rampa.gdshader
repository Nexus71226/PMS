shader_type canvas_item;

uniform vec4 color_pintura : source_color = vec4(0.12, 0.82, 0.23, 1.0);
uniform float altura_derecha : hint_range(0.0, 1.0) = 0.5;
uniform float altura_izquierda : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	float borde = 1.0 - mix(altura_izquierda, altura_derecha, UV.x);
	float suavizado = fwidth(UV.y) * 1.5;
	float a = smoothstep(borde - suavizado, borde + suavizado, UV.y);
	COLOR = vec4(color_pintura.rgb, color_pintura.a * a);
}
