// Samples strongest nearby light source for character directional rim-lighting & smoke tinting.
// argument0 = x, argument1 = y. Returns array [dx, dy, colour, strength].
// Checks oGfxEnv's live viewport lamp list, recent muzzle flashes, and falls back to cool moonlight in dark rooms!
var tx = argument0;
var ty = argument1;
var tbest = 0.08;
var tdx = -0.5;
var tdy = -0.85;
var tcol = make_color_rgb(105, 150, 225); // subtle cold moonlight silhouette in unlit rooms
// 1. Live viewport lamps (respects power cuts & shot-out fixtures)
var tenv = noone;
with (oGfxEnv)
    tenv = id;
if (tenv != noone)
{
    var tln = tenv.lamp_n;
    for (var i = 0; i < tln; i++)
    {
        var lxx = tenv.lamp_sx[i];
        var lyy = tenv.lamp_sy[i];
        if (abs(tx - lxx) < 240 && abs(ty - lyy) < 240)
        {
            var td = point_distance(tx, ty, lxx, lyy);
            if (td < 240)
            {
                var tw = tenv.lamp_br[i] * sqr(1 - (td / 240));
                if (tw > tbest)
                {
                    tbest = tw;
                    var inv = 1 / max(1, td);
                    tdx = (lxx - tx) * inv;
                    tdy = (lyy - ty) * inv;
                    tcol = tenv.lamp_col[i];
                }
            }
        }
    }
}
// 2. Recent gunfire muzzle flash bounce (dramatic brief warm highlight on shooters & nearby targets!)
if (global.gfx_muzzle_t > 0)
{
    var tmd = point_distance(tx, ty, global.gfx_muzzle_x, global.gfx_muzzle_y);
    if (tmd < 220)
    {
        var tmw = (global.gfx_muzzle_t / 5) * 0.95 * (1 - (tmd / 220));
        if (tmw > tbest)
        {
            tbest = tmw;
            var minv = 1 / max(1, tmd);
            tdx = (global.gfx_muzzle_x - tx) * minv;
            tdy = (global.gfx_muzzle_y - ty) * minv;
            tcol = global.gfx_muzzle_c;
        }
    }
}
// 3. Thunder flash rim override
if (global.gfx_flash_l > 0.35 && (global.gfx_flash_l * 0.8) > tbest)
{
    tbest = global.gfx_flash_l * 0.8;
    tdx = -0.3;
    tdy = -0.95;
    tcol = make_color_rgb(185, 220, 255);
}
var tres;
tres[0] = tdx;
tres[1] = tdy;
tres[2] = tcol;
tres[3] = clamp(tbest, 0, 1);
return tres;
