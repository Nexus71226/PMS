shader_type canvas_item;

uniform vec4 color_brillo : source_color = vec4(1.0, 0.85, 0.3, 1.0);
uniform float velocidad = 0.35;
uniform float ancho : hint_range(0.02, 0.5) = 0.12;
uniform float intensidad : hint_range(0.0, 1.0) = 0.55;
uniform float pausa = 1.0;

void fragment() {
	float d = (UV.x + UV.y * 0.6) / 1.6;
	float p = fract(TIME * velocidad) * (1.0 + 2.0 * ancho + pausa) - ancho;
	float banda = smoothstep(ancho, 0.0, abs(d - p));
	COLOR = vec4(color_brillo.rgb, banda * intensidad);
}
