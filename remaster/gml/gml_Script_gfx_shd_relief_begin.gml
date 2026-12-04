// Binds shd_relief for the next sprite draws: relief and highlights lit by the strongest light near (world_x, world_y).
// argument0 = texel w, argument1 = texel h (texture_get_texel_width/height of the sprite's texture),
// argument2 = world x, argument3 = world y, argument4 = spec strength (0..1).
// Returns 1 when the shader is bound (then call gfx_shd_relief_end() after drawing), 0 when nothing was done.
if (!global.gfx_on || !global.gfx_shade || !global.gfx_shd_relief)
    return 0;
var tl = gfx_shade_light(argument2, argument3);
var tc = tl[2];
shader_set(shd_relief);
// z = bump depth: subtle tactile relief without embossing crisp pixel art
shader_set_uniform_f(global.gfx_shd_rl_t, argument0, argument1, 1.25, clamp(argument4, 0, 1));
shader_set_uniform_f(global.gfx_shd_rl_l, tl[0], tl[1], tl[3], 0);
shader_set_uniform_f(global.gfx_shd_rl_c, colour_get_red(tc) / 255, colour_get_green(tc) / 255, colour_get_blue(tc) / 255, 0);
return 1;
