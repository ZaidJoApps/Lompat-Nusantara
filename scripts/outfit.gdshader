shader_type canvas_item;
// Recolours Bimo's shirt and shorts (mask r / g) and can print a pattern on the shirt. `head` = his headband in this
// drawing: the pattern hangs on it, so it moves with the body.
uniform sampler2D mask : filter_linear;
uniform vec4 shirt : source_color;
uniform vec4 shorts : source_color;
uniform vec4 ink : source_color = vec4(1.0);
uniform int pattern = 0;
uniform vec2 head = vec2(140.0, 72.0);
varying vec4 tint;
void vertex() { tint = COLOR; }      // the sprite's own modulate (COLOR in fragment() already holds the texture)
float print_at(vec2 p) {
	if (pattern == 1) {                                  // kawung: four petals
		vec2 q = abs(fract(p / 26.0) - 0.5) * 26.0; float a = length((q - vec2(6.0)) * mat2(vec2(0.707, 0.707), vec2(-0.707, 0.707)) * vec2(0.62, 1.25));
		return 1.0 - smoothstep(3.4, 4.6, a);
	}
	if (pattern == 2) { float s = p.x + p.y + 3.0 * sin((p.x - p.y) * 0.45); return smoothstep(0.42, 0.5, abs(fract(s / 17.0) - 0.5) + 0.16); }      // parang: wavy diagonals
	if (pattern == 3) { float s = p.y + 3.5 * sin(p.x * 0.38); return 1.0 - smoothstep(0.16, 0.24, abs(fract(s / 17.0) - 0.5)); }                    // waves
	if (pattern == 4) { float s = p.y + 5.0 * sin(p.x * 0.17) + 2.0 * sin(p.x * 0.5); return 1.0 - smoothstep(0.13, 0.2, abs(fract(s / 15.0) - 0.5) * (1.0 + 0.6 * sin(p.x * 0.21))); }      // tiger
	if (pattern == 5) { vec2 q = fract(vec2(p.x / 15.0 + 0.5 * floor(p.y / 13.0), p.y / 13.0)); return 1.0 - smoothstep(-0.06, 0.06, abs(q.x - 0.5) - q.y * 0.42); }                      // durian spikes
	if (pattern == 6) { vec2 q = abs(fract(vec2(p.x / 24.0 + 0.5 * floor(p.y / 22.0), p.y / 22.0)) - 0.5) * 23.0; return 1.0 - smoothstep(4.6, 6.0, q.x + q.y + 1.2 * sqrt(q.x * q.y)); }  // stars
	return 0.0;
}
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	vec2 m = texture(mask, UV).rg;
	float light = max(c.r, max(c.g, c.b));
	vec2 p = mod(UV / TEXTURE_PIXEL_SIZE, vec2(272.0, 256.0)) - head;
	float k = pattern > 0 && p.y > 22.0 ? print_at(p) : 0.0;      // the headband stays plain
	vec3 a = mix(shirt.rgb, ink.rgb, k) * (light / 0.84);
	vec3 b = shorts.rgb * (light / 0.93);
	c.rgb = mix(mix(c.rgb, min(a, vec3(1.0)), m.r), min(b, vec3(1.0)), m.g);
	COLOR = c * tint;
}
