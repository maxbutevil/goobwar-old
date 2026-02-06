shader_type canvas_item;

uniform float progress : hint_range(-1.0, 1.0);

uniform vec2 screen_size = vec2(640.0, 360.0);
uniform float square_size = 5.0;

//uniform sampler2D shift_map;

const float UPTIME = 0.3;
const float DOWNTIME = 0.15;

const float SLOPE = 1.0 / (UPTIME + DOWNTIME - 1.0);
const float INTERCEPT = -SLOPE * (1.0 - DOWNTIME);
const float SHIFT_SPREAD = DOWNTIME;

void color_from_offset(vec2 offset, vec2 square_current_size, out vec4 color) {
	
	vec2 delta_vec = abs(offset) * 2.0 - square_current_size;
	float delta = max(delta_vec.x, delta_vec.y);
	
	if (delta <= 0.0) {
		color = vec4(0.0, 0.0, 0.0, 1.0);
	}
	else if (delta <= 2.0) {
		//color = vec4(0.0, 0.0, 0.0, 1.0 - 0.5 * (delta/1.0));
		color = vec4(0.0, 0.0, 0.0, 0.5);
	}
	
	/*if (all(lessThanEqual(abs(square_offset) * 2.0, square_current_size))) {
		COLOR = vec4(0.0, 0.0, 0.0, 1.0);
	}*/
	
}

float shift(vec2 position) {
	//return 0.0;
	
	return SHIFT_SPREAD * sin(
		position.x * 0.05 + position.y * 0.04
	);
	
	/*return SHIFT_SPREAD * sin(
		(position.x - 0.2) * (position.x + 0.2) +
		(position.y - 0.2) * (position.y + 0.2)
	);*/
	
	/*return SHIFT_SPREAD * sin(
		(position.x - 175.0) * (position.x + 65.0) +
		(position.y - 105.0) * (position.y + 215.0)
	);*/
	
	//return SHIFT_SPREAD * (-1.0 + 2.0 * texture(shift_map, position).r);
}
float square_scale(vec2 position) {
	
	return INTERCEPT + SLOPE * abs(progress + shift(position));
}

void fragment() {
	
	if (progress >= -0.99 && progress <= 0.99) {
		
		vec2 pixel_position = floor((UV - vec2(0.5, 0.5)) * screen_size);
		
		vec2 square_offset = mod(pixel_position, square_size) - vec2(square_size, square_size)/2.0;
		vec2 square_position = pixel_position - square_offset;
		//vec2 square_offset = (mod(pixel_position/square_size, 1.0) - vec2(0.5, 0.5)) * 2.0;
		vec2 square_current_size = vec2(square_size * square_scale(square_position));
		
		color_from_offset(square_offset, square_current_size, COLOR);
		
	}
	
	
	
}