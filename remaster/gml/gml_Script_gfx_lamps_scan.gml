// oGfxEnv scope: Scans all live vanilla lights inside the extended viewport once per frame.
// Respects shot-out lights (image_alpha <= 0.05), flipped switches (turned_off), and power cuts (!global.power_on)!
// Populates lamp_n and arrays: lamp_x, lamp_y, lamp_col, lamp_br, lamp_kind (0 electric cone, 1 warm fire/candle, 2 spot),
// lamp_dir, lamp_cone, lamp_id.
lamp_n = 0;
var vx1 = view_xview[0] - 180;
var vy1 = view_yview[0] - 180;
var vx2 = view_xview[0] + view_wview[0] + 180;
var vy2 = view_yview[0] + view_hview[0] + 180;
var tenv = id;
var tmax = 32;
// Chapter default lamp tint when vanilla oLightDynamic uses pure white (c_white)
var tdef_c = make_color_rgb(255, 212, 148);
if (room == rm_apt)
    tdef_c = make_color_rgb(255, 198, 128);
else if (room == global.mission_room)
{
    var trs = string_lower(global.current_room_string);
    if (global.background_type == 4)
        tdef_c = make_color_rgb(220, 232, 255);
    else if (global.background_type == 3 || string_pos("lv3_", trs) == 1)
        tdef_c = make_color_rgb(175, 228, 235);
    else if (string_pos("lv2_", trs) == 1)
        tdef_c = make_color_rgb(255, 125, 195);
}
// 1. Vanilla oLightDynamic instances (covers fixtures, streetlamps, dock lights, apartment lamps, etc.)
with (oLightDynamic)
{
    if (tenv.lamp_n < tmax && !turned_off && (!can_turn_off || global.power_on) && image_alpha > 0.06 && x >= vx1 && x <= vx2 && y >= vy1 && y <= vy2)
    {
        var ti = tenv.lamp_n;
        var tc = image_blend;
        if (tc == c_white)
            tc = tdef_c;
        tenv.lamp_x[ti] = x;
        tenv.lamp_y[ti] = y;
        tenv.lamp_col[ti] = tc;
        tenv.lamp_br[ti] = clamp(image_alpha, 0.15, 1.0);
        tenv.lamp_kind[ti] = 0;
        tenv.lamp_dir[ti] = 270;
        tenv.lamp_cone[ti] = 88;
        if (cone < 300)
        {
            tenv.lamp_kind[ti] = 2;
            tenv.lamp_dir[ti] = direction;
            tenv.lamp_cone[ti] = clamp(cone, 28, 120);
        }
        tenv.lamp_id[ti] = id;
        tenv.lamp_sx[ti] = x;
        tenv.lamp_sy[ti] = y;
        tenv.lamp_ang[ti] = tenv.lamp_dir[ti];
        tenv.lamp_n++;
    }
}
// Precompute live pendulum swing offsets ONCE per frame for all scanned electric fixtures (O(N) instead of O(enemies*lamps*sw)!)
for (var lsi = 0; lsi < lamp_n; lsi++)
{
    var lsa = gfx_arch_lamp_swing(lamp_x[lsi], lamp_y[lsi]);
    lamp_ang[lsi] = lamp_dir[lsi] + lsa;
    lamp_sx[lsi] = lamp_x[lsi] + global.gfx_sw_qdx;
    lamp_sy[lsi] = lamp_y[lsi] + global.gfx_sw_qdy;
}
// 2. Candles & Fires (always warm orange-gold, survive power cuts!)
with (oSmallCandle1)
{
    if (tenv.lamp_n < tmax && x >= vx1 && x <= vx2 && y >= vy1 && y <= vy2)
    {
        var ti2 = tenv.lamp_n;
        tenv.lamp_x[ti2] = x;
        tenv.lamp_y[ti2] = y - 8;
        tenv.lamp_sx[ti2] = x;
        tenv.lamp_sy[ti2] = y - 8;
        tenv.lamp_col[ti2] = make_color_rgb(255, 175, 78);
        tenv.lamp_br[ti2] = 0.65;
        tenv.lamp_kind[ti2] = 1;
        tenv.lamp_dir[ti2] = 270;
        tenv.lamp_ang[ti2] = 270;
        tenv.lamp_cone[ti2] = 360;
        tenv.lamp_id[ti2] = id;
        tenv.lamp_n++;
    }
}
with (oCandleHang1)
{
    if (tenv.lamp_n < tmax && x >= vx1 && x <= vx2 && y >= vy1 && y <= vy2)
    {
        var ti3 = tenv.lamp_n;
        tenv.lamp_x[ti3] = x;
        tenv.lamp_y[ti3] = y + 8;
        tenv.lamp_sx[ti3] = x;
        tenv.lamp_sy[ti3] = y + 8;
        tenv.lamp_col[ti3] = make_color_rgb(255, 182, 86);
        tenv.lamp_br[ti3] = 0.78;
        tenv.lamp_kind[ti3] = 1;
        tenv.lamp_dir[ti3] = 270;
        tenv.lamp_ang[ti3] = 270;
        tenv.lamp_cone[ti3] = 110;
        tenv.lamp_id[ti3] = id;
        tenv.lamp_n++;
    }
}
with (oFire)
{
    if (tenv.lamp_n < tmax && x >= vx1 && x <= vx2 && y >= vy1 && y <= vy2)
    {
        var ti4 = tenv.lamp_n;
        tenv.lamp_x[ti4] = x;
        tenv.lamp_y[ti4] = y - 14;
        tenv.lamp_sx[ti4] = x;
        tenv.lamp_sy[ti4] = y - 14;
        tenv.lamp_col[ti4] = make_color_rgb(255, 138, 52);
        tenv.lamp_br[ti4] = 0.85;
        tenv.lamp_kind[ti4] = 1;
        tenv.lamp_dir[ti4] = 270;
        tenv.lamp_ang[ti4] = 270;
        tenv.lamp_cone[ti4] = 360;
        tenv.lamp_id[ti4] = id;
        tenv.lamp_n++;
    }
}
