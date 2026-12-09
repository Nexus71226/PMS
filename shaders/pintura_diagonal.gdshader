shader_type canvas_item;

uniform vec4 color_pintura : source_color = vec4(0.04, 0.24, 1.0, 1.0);
uniform float borde : hint_range(-1.0, 1.0) = 0.20;
uniform float inclinacion : hint_range(-1.0, 1.0) = -0.70;
uniform float ondulacion : hint_range(0.0, 0.3) = 0.05;
uniform float cerdas : hint_range(0.0, 0.2) = 0.02;
uniform float semilla = 1.0;

float hash(float n) {
	return fract(sin(n * 127.1 + semilla * 311.7) * 43758.5453);
}

float ruido(float x) {
	float i = floor(x);
	float f = fract(x);
	f = f * f * (3.0 - 2.0 * f);
	return mix(hash(i), hash(i + 1.0), f);
}

void fragment() {
	float y = UV.y;
	float onda = (ruido(y * 3.0) - 0.5) * 2.0 * ondulacion;
	float fino = (hash(floor(y * 90.0)) - 0.5) * 2.0 * cerdas;
	float larga = step(0.93, hash(floor(y * 40.0) + 7.0)) * hash(floor(y * 40.0) + 3.0) * 0.06;

	float borde_y = borde + inclinacion * (y - 0.5) + onda + fino - larga;
	float a = smoothstep(borde_y, borde_y + 0.005, UV.x);

	COLOR = vec4(color_pintura.rgb, color_pintura.a * a);
}
