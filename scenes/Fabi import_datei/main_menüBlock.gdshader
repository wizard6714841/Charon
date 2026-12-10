shader_type canvas_item;

uniform vec4 fog_color : source_color = vec4(0.5, 0.6, 0.7, 1.0);
uniform float speed = 0.5;
uniform float density = 0.5;

// Einfache Pseudo-Noise-Funktion
float noise(vec2 uv) {
    return fract(sin(dot(uv, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
    vec2 uv = UV;
    
    // Bewege den Nebel über die Zeit nach rechts/oben
    uv.x += TIME * speed * 0.1;
    uv.y += sin(TIME * speed * 0.05) * 0.1;
    
    // Generiere Nebelstruktur (stark vereinfacht, für echten Nebel nutzt man oft eine NoiseTexture)
    float n = noise(floor(uv * 20.0));
    
    // Nebelrand-Steuerung: Blende den Nebel nach oben hin aus (Alpha-Verlauf)
    // UV.y geht von 0 (oben) bis 1 (unten)
    float edge_fade = smoothstep(0.0, 1.0, UV.y); 
    
    // Berechne finale Sichtbarkeit
    float alpha = clamp(n * density * edge_fade, 0.0, 1.0);
    
    COLOR = vec4(fog_color.rgb, fog_color.a * alpha);
}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}
