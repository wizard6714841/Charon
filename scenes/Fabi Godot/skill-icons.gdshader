shader_type canvas_item;

// 0.0 = komplett rund (Kreis/Ellipse), 0.5 = stark abgerundete Ecken
uniform float radius : hint_range(0.0, 0.5) = 0.5;
// Weichheit der Kante für saubere Anti-Aliasing-Ränder
uniform float smoothness : hint_range(0.001, 0.1) = 0.01;

void fragment() {
	// UV geht von (0,0) oben links bis (1,1) unten rechts
	vec2 pos = abs(UV - vec2(0.5)) - (vec2(0.5) - vec2(radius));
	float dist = length(max(pos, vec2(0.0))) + min(max(pos.x, pos.y), 0.0) - radius;
	
	float alpha = 1.0 - smoothstep(-smoothness, smoothness, dist);
	vec4 tex_color = texture(TEXTURE, UV);
	
	COLOR = vec4(tex_color.rgb, tex_color.a * alpha);
}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}
