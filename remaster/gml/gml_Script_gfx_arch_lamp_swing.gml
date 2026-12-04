// Live swing of the pendulum lamp whose bulb rests nearest (argument0, argument1), within 28px.
// Returns the swing angle delta in degrees (add to the cone direction; + = bulb swung right).
// Also sets global.gfx_sw_qdx / gfx_sw_qdy to that bulb's live offset (add to the cone apex), 0 if none.
global.gfx_sw_qdx = 0;
global.gfx_sw_qdy = 0;
if (global.gfx_arch_room != room)
    return 0;
var tbest = 28;
var tang = 0;
for (var i = 0; i < global.gfx_sw_n; i++)
{
    var td = point_distance(argument0, argument1, global.gfx_sw_bx[i], global.gfx_sw_by[i]);
    if (td < tbest)
    {
        tbest = td;
        tang = global.gfx_sw_ang[i];
        global.gfx_sw_qdx = global.gfx_sw_x[i];
        global.gfx_sw_qdy = global.gfx_sw_y[i];
    }
}
return tang;
