shader_type canvas_item;
render_mode unshaded;
uniform sampler2D scene_a : source_color, filter_linear, repeat_disable;
uniform sampler2D scene_b : source_color, filter_linear, repeat_disable;
uniform sampler2D mask_tex : filter_linear, repeat_disable;
uniform float progress : hint_range(0,1) = 0.0;
uniform float smoothness : hint_range(0.002,0.35) = 0.035;
uniform vec4 edge_glow_color : source_color = vec4(1.0,0.68,0.2,0.0);
uniform bool reverse = false;
void fragment(){
    float m = texture(mask_tex, UV).r;
    if(reverse){ m = 1.0-m; }
    float w = max(smoothness,0.002);
    float d = mix(-w,1.0+w,progress)-m;
    float t = smoothstep(-w,w,d);
    vec4 col = mix(texture(scene_a,UV),texture(scene_b,UV),t);
    col.rgb += edge_glow_color.rgb * edge_glow_color.a * (4.0*t*(1.0-t));
    COLOR = col;
}
