shader_type canvas_item;
uniform sampler2D mask : filter_linear;
uniform vec4 shirt : source_color;
uniform vec4 shorts : source_color;
varying vec4 tint;
void vertex() { tint = COLOR; }      // the sprite's own modulate (COLOR in fragment() already holds the texture)
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	vec2 m = texture(mask, UV).rg;
	float light = max(c.r, max(c.g, c.b));
	vec3 a = shirt.rgb * (light / 0.84);
	vec3 b = shorts.rgb * (light / 0.93);
	c.rgb = mix(mix(c.rgb, min(a, vec3(1.0)), m.r), min(b, vec3(1.0)), m.g);
	COLOR = c * tint;
}
