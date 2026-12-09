shader_type canvas_item;
// gentle shimmering water for the background
uniform vec4 base_color : source_color = vec4(0.278, 0.671, 0.663, 1.0);
uniform vec4 light_color : source_color = vec4(0.42, 0.80, 0.78, 1.0);

varying vec2 world_pos;

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

void fragment() {
	vec2 cell = floor(world_pos / 8.0);
	float t = TIME * 0.6;
	float w = sin(cell.x * 0.35 + t * 2.0 + sin(cell.y * 0.21 + t)) * sin(cell.y * 0.5 - t * 1.3);
	float sparkle = step(0.992, hash(cell + floor(t * 1.5)));
	float m = smoothstep(0.75, 0.95, w) * 0.3 + sparkle * 0.45;
	COLOR = mix(base_color, light_color, m);
}
