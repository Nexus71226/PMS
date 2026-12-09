shader_type canvas_item;

uniform sampler2D pantalla : hint_screen_texture, filter_linear_mipmap;
uniform float desenfoque : hint_range(0.0, 6.0) = 0.0;
uniform float oscuro : hint_range(0.0, 1.0) = 0.0;
uniform vec4 tinte : source_color = vec4(0.01, 0.05, 0.07, 1.0);

void fragment() {
	vec2 uv = SCREEN_UV;
	vec3 c;
	if (desenfoque > 0.01) {
		vec2 o = exp2(desenfoque) * 1.2 / vec2(textureSize(pantalla, 0));
		c = textureLod(pantalla, uv, desenfoque).rgb * 0.25;
		c += textureLod(pantalla, uv + vec2(o.x, 0.0), desenfoque).rgb * 0.125;
		c += textureLod(pantalla, uv - vec2(o.x, 0.0), desenfoque).rgb * 0.125;
		c += textureLod(pantalla, uv + vec2(0.0, o.y), desenfoque).rgb * 0.125;
		c += textureLod(pantalla, uv - vec2(0.0, o.y), desenfoque).rgb * 0.125;
		c += textureLod(pantalla, uv + o, desenfoque).rgb * 0.0625;
		c += textureLod(pantalla, uv - o, desenfoque).rgb * 0.0625;
		c += textureLod(pantalla, uv + vec2(o.x, -o.y), desenfoque).rgb * 0.0625;
		c += textureLod(pantalla, uv + vec2(-o.x, o.y), desenfoque).rgb * 0.0625;
	} else {
		c = textureLod(pantalla, uv, 0.0).rgb;
	}
	vec2 v = uv - 0.5;
	c = mix(c, tinte.rgb, oscuro) * (1.0 - dot(v, v) * 1.1 * oscuro);
	COLOR = vec4(c, 1.0);
}
