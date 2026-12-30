shader_type spatial;
uniform sampler2D steel : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D wear : filter_linear_mipmap_anisotropic, repeat_enable;
varying vec2 deck;

void vertex() {
	deck = VERTEX.xz;
}

float footprint(vec2 p, vec2 half_size) {
	return smoothstep(0.0, .39, length(max(abs(p)-half_size,vec2(0.0))));
}

void fragment() {
	vec2 p = vec2(abs(deck.x),deck.y);
	float cavity = min(footprint(p-vec2(0,-.1), vec2(.72,.41)),
		footprint(p-vec2(0,2), vec2(.28,.25)));
	cavity = min(cavity, footprint(p-vec2(2.1,-3.6),vec2(.91,.29)));
	cavity = min(cavity, footprint(p-vec2(3.2,-.3),vec2(.3,.83)));
	cavity = min(cavity, footprint(deck-vec2(2.8,3.7),vec2(.48,.23)));
	cavity = min(cavity, smoothstep(.0,.54,4.0-p.x));
	float patina = texture(wear,deck*.54).r;
	float brushing = texture(wear,deck*vec2(.9,14.)).r;
	vec3 color = texture(steel,deck*.94).rgb * vec3(.124,.148,.175);
	color *= .73 + .44*patina + .16*brushing;
	float stripe = step(1.73,p.x)*step(p.x,1.91)*step(abs(p.y-3.6),.38);
	float diagonal = step(.5,fract((p.x+p.y)*6.));
	color = mix(color,mix(vec3(.027),vec3(.65,.31,.061),diagonal),stripe*.74);
	ALBEDO = color * mix(.23,1.,cavity);
	ROUGHNESS = clamp(.24+.34*patina+.07*brushing,.27,.68);
	METALLIC = .45;
	SPECULAR = .49;
}
