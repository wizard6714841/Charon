shader_type canvas_item;

uniform vec4 fog_color : source_color = vec4(0.1, 0.1, 0.1, 1.0); // Nebelfarbe
uniform float intensity : hint_range(0.0, 5.0) = 1.0;            // Stärke des Nebels
uniform float falloff : hint_range(0.0, 2.0) = 0.5;              // Weichheit der Kante

void fragment() {
    // Berechnet die Distanz von der Mitte des Bildschirms (0.5, 0.5)
    float distance_from_center = distance(UV, vec2(0.5));
    
    // Erzeugt den Verlauf zum Rand hin
    float fog_effect = smoothstep(falloff, 1.0, distance_from_center * intensity);
    
    // Weist die Farbe zu und nutzt den Effekt als Transparenz (Alpha)
    COLOR = vec4(fog_color.rgb, fog_effect * fog_color.a);
}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}
