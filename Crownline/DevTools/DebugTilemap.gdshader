shader_type spatial;
render_mode unshaded;

uniform vec3 fillWalkableColour : source_color = vec3(1.0);
uniform vec3 fillBlockedColour : source_color = vec3(1.0);
uniform vec3 outlineColour : source_color = vec3(1.0);
uniform float outlineCutoffInside = 0.8;
uniform float outlineCutoffOutside = 0.9;

// Varying lets it pass from vertex() to fragment()
// Flat ensures the value is not modified (not interpolated between vertices)
varying flat float walkable;

void vertex() {
	// Get the custom availability flag passed via the vertex
	walkable = CUSTOM0.r;
}

void fragment() {
	// Adjust coords to be of the range -1,-1 to 1,1 instead of 0,0 to 1,1
	vec2 offsetFromCenter = (UV * 2.0) - 1.0;
	
	// Get the distance of pixel from center of square using the Chebyshev distance
	// Produces a distance that reads like a square rather than a circle (which would be produced by the pythagorean theorem)
	// https://en.wikipedia.org/wiki/Chebyshev_distance
	float distFromCenter = max(abs(offsetFromCenter.x), abs(offsetFromCenter.y));
	
	float smoothDistFromCenter = smoothstep(outlineCutoffInside, outlineCutoffOutside, distFromCenter);
	vec3 fillColour = mix(fillBlockedColour, fillWalkableColour, walkable);
	vec3 outputColour = mix(fillColour, outlineColour, smoothDistFromCenter);
	ALBEDO = outputColour;
}
