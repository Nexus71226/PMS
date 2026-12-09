shader_type canvas_item;

uniform vec4 color_pintura : source_color = vec4(0.9, 0.1, 0.17, 1.0);
uniform int forma : hint_range(0, 3) = 0;
uniform float tamano : hint_range(0.0, 1.5) = 0.8;
uniform float inclinacion : hint_range(-1.0, 1.0) = -0.7;
uniform float ondulacion : hint_range(0.0, 0.3) = 0.05;
uniform float cerdas : hint_range(0.0, 0.2) = 0.02;
uniform vec2 centro = vec2(0.75, 0.5);
uniform float relacion = 2.2;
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

float rugoso(float t) {
	float onda = (ruido(t * 3.0) - 0.5) * 2.0 * ondulacion;
	float fino = (hash(floor(t * 90.0)) - 0.5) * 2.0 * cerdas;
	float larga = step(0.93, hash(floor(t * 40.0) + 7.0)) * hash(floor(t * 40.0) + 3.0) * 0.06;
	return onda + fino - larga;
}

void fragment() {
	float a = 0.0;
	if (forma == 0) {
		float e = (1.0 - tamano) + inclinacion * (UV.y - 0.5) + rugoso(UV.y);
		a = smoothstep(e, e + 0.005, UV.x);
	} else if (forma == 1) {
		float e = 1.0 - tamano * pow(UV.x, 2.5) + rugoso(UV.x);
		a = smoothstep(e, e + 0.005, UV.y);
	} else if (forma == 2) {
		vec2 p = (UV - centro) * vec2(relacion, 1.0);
		float ang = atan(p.y, p.x) + 3.14159;
		float r = tamano + (ruido(ang * 1.2) - 0.5) * 2.0 * ondulacion + (hash(floor(ang * 70.0)) - 0.5) * 2.0 * cerdas;
		a = 1.0 - smoothstep(r - 0.005, r, length(p));
	} else {
		float e = (1.0 - tamano) + inclinacion * (UV.x - 0.5) + rugoso(UV.x);
		a = smoothstep(e, e + 0.005, UV.y);
	}
	COLOR = vec4(color_pintura.rgb, color_pintura.a * a);
}
