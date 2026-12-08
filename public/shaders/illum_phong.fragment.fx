#version 300 es
precision mediump float;

// Input
in vec3 model_position;
in vec3 model_normal;
in vec2 model_uv;

// Uniforms
// material
uniform vec3 mat_color;
uniform vec3 mat_specular;
uniform float mat_shininess;
uniform sampler2D mat_texture;
// camera
uniform vec3 camera_position;
// lights
uniform vec3 ambient; // Ia
uniform int num_lights;
uniform vec3 light_positions[8];
uniform vec3 light_colors[8]; // Ip
uniform int active_light;

// Output
out vec4 FragColor;

void main() {
    // Color
    vec3 light_pos = light_positions[active_light];
    vec3 light_col = light_colors[active_light];

    vec3 model_color = mat_color * texture(mat_texture, model_uv).rgb;

    vec3 L = normalize(light_pos - model_position);
    
    float angle = dot(model_normal, L);
    angle = max(0.0, angle);

    vec3 R = 2.0 * angle * model_normal - L;

    vec3 V = normalize(camera_position - model_position);

    vec3 final_ambient = ambient * model_color;
    vec3 final_diffuse = light_col * angle * model_color;
    vec3 final_specular = light_col * mat_specular * pow(max(0.0, dot(R, V)), mat_shininess);

    FragColor = vec4(final_ambient + final_diffuse + final_specular, 1.0);
}
