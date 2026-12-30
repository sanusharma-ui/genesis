shader_type spatial;
render_mode unshaded, cull_disabled;

uniform float fragment_x = 5.0;

float hash(vec2 p) {
	vec3 q = fract(vec3(p.xyx)*vec3(.1031,.11369,.13787));
	q += dot(q,q.yzx+19.19);
	return fract((q.x+q.y)*q.z);
}
float noise2(vec2 p) {
	vec2 i=floor(p), f=fract(p);
	f=f*f*(3.0-2.0*f);
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),
		mix(hash(i+vec2(0,1)),hash(i+1.0),f.x),f.y);
}
void fragment() {
	vec3 ray = mat3(INV_VIEW_MATRIX)*(-VIEW);
	vec2 sky = vec2(atan(-ray.x,ray.z),asin(ray.y));
	vec2 cell = sky*165.0;
	float seed = hash(floor(cell));
	float star = step(.925,seed)*(1.0-smoothstep(.0,.24,length(fract(cell)-.5)));
	vec3 space = vec3(.009,.016,.029)+vec3(.74,.85,1.0)*star;
	float d = dot(ray,normalize(vec3(-.16,-.56,.82)))-.80;
	float limb = sqrt(max(0.0,d));
	vec2 uv = vec2(sky.x*7.,limb*10.);
	uv += noise2(uv*2.)*.26;
	float cloud = noise2(uv)*.42+noise2(uv*3.)*.28+noise2(uv*7.)*.19+noise2(uv*18.)*.11;
	vec3 ocean = mix(vec3(.035,.13,.25),vec3(.68,.79,.84),smoothstep(.42,.72,cloud));
	ocean *= .32+.66*smoothstep(-.48,.44,sky.x);
	vec3 color = mix(space,ocean,smoothstep(-.001,.001,d));
	color += vec3(.15,.45,.92)*exp(-abs(d)*118.)+vec3(.62,.8,1.)*exp(-abs(d)*640.);
	vec2 shard = sky-vec2(fragment_x,.069-.083*fragment_x);
	float a = fragment_x*6.;
	shard = mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)))*shard;
	if (abs(shard.x)<.035 && abs(shard.y)<.012 && shard.y+shard.x*.34<.016) {
		color = vec3(.065,.085,.108) + step(.008,shard.y)*vec3(.28,.42,.51);
	}
	float edge = min(min(UV.x,1.-UV.x),min(UV.y,1.-UV.y));
	ALBEDO = color + vec3(.04,.08,.105)*exp(-edge*24.);
}
