// Emberfall water: clear blue-green, moving ripples, bright sun glints, see-through at the edges.
shader_type spatial;
render_mode blend_mix, depth_draw_always, cull_back, specular_schlick_ggx;

uniform vec4 shallow : source_color = vec4(0.32, 0.62, 0.62, 1.0);
uniform vec4 deep : source_color = vec4(0.08, 0.28, 0.42, 1.0);
uniform sampler2D ripples : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D depth_tex : hint_depth_texture, filter_linear_mipmap;
uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform vec2 flow = vec2(0.0, 0.25);
uniform float clarity = 1.6;

varying vec3 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	VERTEX.y += sin(world_pos.x * 0.7 + TIME * 1.3) * 0.02 + cos(world_pos.z * 0.9 + TIME * 1.1) * 0.02;
}

void fragment() {
	vec2 uv1 = world_pos.xz * 0.16 + flow * TIME * 0.35;
	vec2 uv2 = world_pos.xz * 0.27 - vec2(flow.y, flow.x) * TIME * 0.2 + vec2(0.3, 0.7);
	vec3 n1 = texture(ripples, uv1).rgb;
	vec3 n2 = texture(ripples, uv2).rgb;
	NORMAL_MAP = normalize(mix(n1, n2, 0.5));
	NORMAL_MAP_DEPTH = 0.6;
	// How deep the water is here (from the depth buffer): shallow edges are clear.
	float scene_depth = textureLod(depth_tex, SCREEN_UV, 0.0).r;
	vec4 world = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, scene_depth, 1.0);
	world.xyz /= world.w;
	float thickness = clamp((-world.z - (-VERTEX.z)) * clarity * 0.5, 0.0, 1.0);
	vec3 col = mix(shallow.rgb, deep.rgb, thickness);
	vec3 behind = textureLod(screen_tex, SCREEN_UV + NORMAL_MAP.xy * 0.004, 0.0).rgb;
	ALBEDO = mix(behind * shallow.rgb * 1.2, col, smoothstep(0.0, 0.6, thickness));
	ROUGHNESS = 0.06;
	METALLIC = 0.0;
	SPECULAR = 0.6;
	ALPHA = 1.0;
}
