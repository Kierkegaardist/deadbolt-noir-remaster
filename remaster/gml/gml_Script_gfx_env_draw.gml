// oGfxEnv Draw_0 (depth 900): Atmospheric skyline mist, subtle night-sky glow, & distant storm lightning bolts
// layered cleanly behind vanilla mission interiors without obscuring vanilla tiles/sprites.
if (!global.gfx_weather)
    exit;
if (room != global.mission_room && room != rm_apt)
    exit;
var vx = view_xview[0];
var vy = view_yview[0];
var vw = view_wview[0];
var vh = view_hview[0];
// Chapter-tuned distant skyline horizon haze
var th_col = make_color_rgb(48, 62, 95);
if (room == rm_apt)
    th_col = make_color_rgb(42, 54, 88);
else if (global.background_type == 4)
    th_col = make_color_rgb(95, 110, 165);
else if (global.background_type == 3 || string_pos("lv3_", string_lower(global.current_room_string)) == 1)
    th_col = make_color_rgb(38, 86, 98);
else if (string_pos("lv2_", string_lower(global.current_room_string)) == 1)
    th_col = make_color_rgb(105, 34, 78);
draw_set_blend_mode(bm_add);
var tha = 0.14 + (0.28 * global.gfx_flash_l);
draw_primitive_begin(pr_trianglestrip);
draw_vertex_colour(vx, vy + (vh * 0.25), th_col, 0);
draw_vertex_colour(vx + vw, vy + (vh * 0.25), th_col, 0);
draw_vertex_colour(vx, vy + vh, th_col, tha);
draw_vertex_colour(vx + vw, vy + vh, th_col, tha);
draw_primitive_end();
// Distant jagged lightning bolt during thunder flashes
if (bolt_t > 0 && bolt_n >= 2)
{
    var tba = clamp(bolt_t / 14, 0, 1);
    var tbl = make_color_rgb(160, 205, 255);
    for (var bi = 0; bi < (bolt_n - 1); bi++)
    {
        var bx1 = vx + (bolt_x[bi] * vw);
        var by1 = vy + (bolt_y[bi] * vh);
        var bx2 = vx + (bolt_x[bi + 1] * vw);
        var by2 = vy + (bolt_y[bi + 1] * vh);
        draw_set_alpha(tba * 0.4);
        draw_line_width_colour(bx1, by1, bx2, by2, 5, tbl, tbl);
        draw_set_alpha(tba * 0.95);
        draw_line_width_colour(bx1, by1, bx2, by2, 1.5, c_white, c_white);
    }
}
draw_set_alpha(1);
draw_set_blend_mode(bm_normal);
