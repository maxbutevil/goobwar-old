shader_type canvas_item;

uniform float progress : hint_range(0.0, 1.0);

uniform vec2 screen_size = vec2(640.0, 360.0);
uniform float square_size = 40.0;



void fragment() {
	
	if (progress >= 1.0) {
		COLOR = vec4(0.0, 0.0, 0.0, 1.0);
	}
	else if (progress > 0.0) {
		
		vec2 pixel = floor(UV * screen_size);
		vec2 offset = (mod(pixel/square_size, 1.0) - vec2(0.5, 0.5)) * 2.0;
		vec2 square_pos = floor(pixel/square_size);
		
		
		
		if (abs(offset.x) < progress && abs(offset.y) < progress) {
			COLOR = vec4(0.0, 0.0, 0.0, 1.0);
		}
	
	}
	
}