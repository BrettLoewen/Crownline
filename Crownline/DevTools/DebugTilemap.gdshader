shader_type spatial;
render_mode unshaded;

uniform vec3 fillColour : source_color = vec3(1.0);
uniform vec3 outlineColour : source_color = vec3(1.0);
uniform float outlineCutoffInside = 0.8;
uniform float outlineCutoffOutside = 0.9;

void vertex() {
}

void fragment() {
	// Adjust coords to be of the range -1,-1 to 1,1 instead of 0,0 to 1,1
	vec2 offsetFromCenter = (UV * 2.0) - 1.0;
	
	// Get distance of pixel from center of range (hypotenuse of triangle created by 0,0 and coords)
	float distFromCenter = sqrt(pow(offsetFromCenter.x, 2.0) + pow(offsetFromCenter.y, 2.0));
	
	float smoothDistFromCenter = smoothstep(outlineCutoffInside, outlineCutoffOutside, distFromCenter);
	vec3 outputColour = mix(fillColour, outlineColour, smoothDistFromCenter);
	ALBEDO = outputColour;
}
