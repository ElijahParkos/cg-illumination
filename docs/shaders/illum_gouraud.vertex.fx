#version 300 es
precision highp float;

// Attributes
in vec3 position;
in vec3 normal;
in vec2 uv;

// Uniforms
// projection 3D to 2D
uniform mat4 world;
uniform mat4 view;
uniform mat4 projection;
// material
uniform vec2 texture_scale;
uniform float mat_shininess;
// camera
uniform vec3 camera_position;
// lights
uniform int num_lights;
uniform vec3 light_positions[8];
uniform vec3 light_colors[8]; // Ip
uniform int active_light;

// Output
out vec2 model_uv;
out vec3 diffuse_illum;
out vec3 specular_illum;

void main() {
    vec3 world_pos = (world * vec4(position, 1.0)).xyz;

    // Calculate variables shared between diffuse and specular
    vec3 light_pos = light_positions[active_light];
    vec3 light_color = light_colors[active_light];

    vec3 N = normalize(mat3(world) * normal);
    vec3 L = normalize(light_pos - world_pos);
    float angle = dot(N, L);

    // Calculate diffuse illumination
    diffuse_illum = light_color * max(0.0, angle); // Still needs to be multiplied component-wise by reflection coefficient in the fragment shader

    // Calculate specular illumination
    vec3 R = (2.0 * angle * N) - L;
    vec3 V = normalize(camera_position - world_pos);
    specular_illum = light_color*pow(max(0.0, dot(R ,V)), mat_shininess); // Still needs to be multiplied component-wise by reflection coefficient in the fragment shader

    // Pass vertex texcoord onto the fragment shader
    model_uv = uv;
    
    
    // Transform and project vertex from 3D world-space to 2D screen-space
    gl_Position = projection * view * vec4(world_pos, 1.0);
}