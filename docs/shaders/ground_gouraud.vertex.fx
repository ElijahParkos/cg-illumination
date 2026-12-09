#version 300 es
precision highp float;

// Attributes
in vec3 position;
in vec2 uv;

// Uniforms
// projection 3D to 2D
uniform mat4 world;
uniform mat4 view;
uniform mat4 projection;
// height displacement
uniform vec2 ground_size;
uniform float height_scalar;
uniform sampler2D heightmap;
// material
uniform float mat_shininess;
uniform vec2 texture_scale;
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
    // Calculate the heightmap displacement
    // We can use just the x component of the color, since grayscale values have the same r, g, and b components
    float d = 2.0 * height_scalar * (texture(heightmap, uv).x - 0.5);
    vec3 displaced_pos = vec3(position.x, position.y + d, position.z);

    // Convert position to world, so that the coordinate systems between the camera/lights align
    vec3 world_pos = (world * vec4(displaced_pos, 1.0)).xyz;

    // Also keep track of the original position in world coordinates (this will be used for the neighbor calculations)
    vec3 original_world_pos = (world * vec4(position, 1.0)).xyz;

    // Calculate the sample positions for nearby vertices
    ivec2 heightmap_size = textureSize(heightmap, 0);
    float offset_horizontal = 1.0 / float(heightmap_size.x);
    float offset_vertical = 1.0 / float(heightmap_size.y);
    float flip = 1.0; // When we go backwards (left/down instead of right/up), the tangent or bitangent will be be backwards, so we'll need to flip the final normal

    vec2 neighbor1_uv; // Neighbor 1 will be one pixel to the right (or left, if it is on the right edge)
    if(uv.x + offset_horizontal <= 1.0) {
        neighbor1_uv = vec2(uv.x + offset_horizontal, uv.y);
    } else {
        neighbor1_uv = vec2(uv.x - offset_horizontal, uv.y);
        flip *= -1.0;
    }

    vec2 neighbor2_uv; // Neighbor 2 will be one pixel up (or down, if it is on the top edge)
    if(uv.y + offset_vertical <= 1.0) {
        neighbor2_uv = vec2(uv.x, uv.y + offset_vertical);
    } else {
        neighbor2_uv = vec2(uv.x, uv.y - offset_vertical);
        flip *= -1.0;
    }

    // If we think of the uv coordinates as percentages of where the vertex is,
    // then the difference between neighbor and original uv times the ground size
    // will give us the difference between the actual vertex's position and the neighbor's position
    float offset_x = (neighbor1_uv.x - uv.x) * ground_size.x;
    float offset_z = (neighbor2_uv.y - uv.y) * ground_size.y;

    float offset_y1 = 2.0 * height_scalar * (texture(heightmap, neighbor1_uv).x - 0.5);
    float offset_y2 = 2.0 * height_scalar * (texture(heightmap, neighbor2_uv).x - 0.5);

    // We need to use the original position (rather than displaced) to calculate neighbor positions
    vec3 neighbor1 = vec3(original_world_pos.x + offset_x, original_world_pos.y + offset_y1, original_world_pos.z);
    vec3 neighbor2 = vec3(original_world_pos.x, original_world_pos.y + offset_y2, original_world_pos.z + offset_z);; 


    vec3 tangent = neighbor1 - world_pos;
    vec3 bitangent = neighbor2 - world_pos;
    // For some reason, I had to swap tangent and bitangent?
    vec3 N = normalize(cross(bitangent, tangent)) * flip;


    // Calculate variables shared between diffuse and specular
    vec3 light_pos = light_positions[active_light];
    vec3 light_color = light_colors[active_light];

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
