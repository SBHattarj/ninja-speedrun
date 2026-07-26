shader_type canvas_item;

uniform vec4 color_match : source_color;
uniform vec4 desired_color : source_color;
uniform float threshold = 0.01;

void fragment() {
	vec4 texture_color = texture(TEXTURE, UV);
	float difference = length(texture_color-color_match);
	if(difference <= threshold) {
		COLOR = desired_color;
	}
}

//void light() {
//	// Called for every pixel for every light affecting the material.
//	// Uncomment to replace the default light processing function with this one.
//}
