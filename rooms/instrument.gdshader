shader_type spatial;
render_mode unshaded;
uniform int instrument = 0;
uniform float level = 0.0;

void fragment() {
	vec2 p = UV-.5;
	vec2 grid = abs(fract(UV*12.)-.5);
	float lines = smoothstep(.45,.5,max(grid.x,grid.y))*.14;
	float mark = 0.;
	if (instrument == 0) {
		float r = length(p);
		mark = 1.-smoothstep(.004,.013,abs(r-.31));
		mark += .65*(1.-smoothstep(.0,.01,abs(r-.19)));
		mark += .55*step(min(abs(p.x),abs(p.y)),.006);
		mark += step(abs(p.y+.11*sin(p.x*8.)),.008);
	} else if (instrument == 1) {
		float band = floor(UV.x*20.);
		float h = .07+level*(.45+.32*sin(band*3.7)+.14*cos(band));
		mark = step(1.-UV.y,h)*step(fract(UV.x*20.),.68);
	} else {
		float wave = sin(p.x*68.)*cos(p.x*23.)*level*.34;
		mark = 1.-smoothstep(.008,.025,abs(p.y-wave));
	}
	mark += step(.47,abs(p.y))*step(.4,fract(UV.x*45.));
	ALBEDO = vec3(.008,.075,.108)+vec3(.24,.86,.99)*(lines+mark*.82);
}
