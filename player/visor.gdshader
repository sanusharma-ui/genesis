shader_type canvas_item;
render_mode unshaded;

uniform float seal = 0.0;
uniform float hypoxia = 0.0;
uniform float waking = 0.0;

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float radius = dot(p, p);
	float rim = smoothstep(0.52, 1.85, radius);
	float pulse = 0.65 + 0.14 * sin(TIME * 6.0);
	float gasket = smoothstep(1.33, 1.38, radius + max(0.0, p.y) * 0.27);
	float lid = smoothstep(1.04 - waking * 1.24, 1.25 - waking * 1.24, abs(p.y) + p.x * p.x * 0.13);
	float opacity = rim * (0.16 + seal * 0.23 + hypoxia * pulse);
	vec3 tint = mix(vec3(0.012,0.028,0.037), vec3(0.17,0.012,0.008), hypoxia);
	COLOR = vec4(tint, max(lid, max(opacity, seal * gasket)));
}
