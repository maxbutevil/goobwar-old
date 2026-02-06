shader_type canvas_item;

const vec2 OFFSET = vec2(0.0, 0.0);
const float CIRCLE_SCALE = 50.0;
const float RADIUS_SCALE = 45.0;

uniform vec2 size = vec2(640.0, 360.0);

uniform float progress : hint_range(0.0, 1.0);

float lengthsq(vec2 a) {
	return a.x * a.x + a.y * a.y;
}
float distancesq(vec2 a, vec2 b) {
	return lengthsq(a - b);
}

float nearest_distancesq(vec2 pos) {
	pos = mod(pos, vec2(CIRCLE_SCALE, CIRCLE_SCALE));
	vec2 nearest;
	float factor = 1.0;
	
	if (pos.x + pos.y < CIRCLE_SCALE * 0.5) {
		factor = 0.8;
		nearest = vec2(0, 0); // Top Left
	}
	else if (pos.x + pos.y > CIRCLE_SCALE * 1.5) {
		factor = 0.8;
		nearest = vec2(CIRCLE_SCALE, CIRCLE_SCALE); // Bottom Right
	}
	else if (pos.x - pos.y > CIRCLE_SCALE * 0.5) {
		factor = 1.2;
		nearest = vec2(CIRCLE_SCALE, 0); // Top Right
	}
	else if (pos.y - pos.x > CIRCLE_SCALE * 0.5) {
		factor = 1.2;
		nearest = vec2(0, CIRCLE_SCALE); // Bottom Left
	}
	else {
		nearest = vec2(CIRCLE_SCALE * 0.5, CIRCLE_SCALE * 0.5); // Center
	}
	
	return factor * distancesq(pos, nearest);
	
}

float get_radius(vec2 pos) {
	return RADIUS_SCALE * progress * (1.0 + 0.2 * sin((pos.x + sin((pos.x + pos.y) * 0.04) * 15.0) * 0.04));
}

void fragment() {
	
	if (progress >= 1.0) {
		COLOR = vec4(0.0, 0.0, 0.0, 1.0);
	}
	else if (progress > 0.0) {
		
		vec2 pixel_uv = floor(UV * size);
		//vec2 pixel_uv = UV * size;
		
		float dist = nearest_distancesq(pixel_uv) - pow(get_radius(pixel_uv), 2.0);
		
		if (dist < 0.0) {
			COLOR = vec4(0.0, 0.0, 0.0, 1.0);
		}
		else if (dist <= 10.0) {
			COLOR = vec4(0.0, 0.0, 0.0, 0.5);
		}
	
	}
	
}