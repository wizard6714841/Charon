shader_type canvas_item;

// Kontrolliert, wie weich die Kanten sind (0.0 = hart, 0.5 = sehr weich)
uniform float smoothness : hint_range(0.0, 0.5) = 0.15;
// Farbe des Nebels (kann im Inspektor geändert werden)
uniform vec4 fog_color : source_color = vec4(0.8, 0.8, 0.8, 1.0);

void fragment() {
    // Berechne den Abstand zu den Rändern (0.0 bis 0.5)
    vec2 edge_dist = min(UV, 1.0 - UV);
    
    // Erzeuge einen weichen Übergang an den X- und Y-Achsen
    float mask_x = smoothstep(0.0, smoothness, edge_dist.x);
    float mask_y = smoothstep(0.0, smoothness, edge_dist.y);
    
    // Kombiniere die Masken, um alle vier Kanten abzurunden
    float final_mask = mask_x * mask_y;
    
    // Wende die Maske auf den Alpha-Kanal der Nebelfarbe an
    COLOR = vec4(fog_color.rgb, fog_color.a * final_mask);
}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}
