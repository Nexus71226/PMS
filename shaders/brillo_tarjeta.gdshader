shader_type canvas_item;

uniform vec4 color_brillo : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform float inclinacion : hint_range(-1.0, 1.0) = 0.6;
uniform bool invertir = false;
uniform float velocidad : hint_range(0.05, 1.5) = 0.35;
uniform float ancho : hint_range(0.01, 0.4) = 0.08;
uniform float intensidad : hint_range(0.0, 1.0) = 0.6;
uniform float pausa : hint_range(0.0, 4.0) = 1.0;
uniform float desfase : hint_range(0.0, 1.0) = 0.0;
uniform bool doble = false;
uniform float separacion : hint_range(0.02, 0.4) = 0.1;

void fragment() {
	float k = inclinacion;
	float d = (UV.x + (k >= 0.0 ? k * UV.y : -k * (1.0 - UV.y))) / (1.0 + abs(k));
	if (invertir) d = 1.0 - d;

	float recorrido = 1.0 + 2.0 * ancho + separacion + pausa;
	float p = fract(TIME * velocidad + desfase) * recorrido - ancho;

	float banda = 1.0 - smoothstep(0.0, ancho, abs(d - p));
	if (doble) {
		banda = max(banda, 0.6 * (1.0 - smoothstep(0.0, ancho, abs(d - (p - separacion)))));
	}
	COLOR = vec4(color_brillo.rgb, color_brillo.a * banda * intensidad);
}
