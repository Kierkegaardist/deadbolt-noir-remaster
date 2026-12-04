// Cast silhouette shadows: toggle + generic per-frame extra light queue (see gfx_cshad_light_push).
global.gfx_cshad_on = 1;
global.gfx_cs_max = 32;
global.gfx_cs_n = 0;
for (var i = global.gfx_cs_max - 1; i >= 0; i--)
{
    global.gfx_cs_x[i] = 0;
    global.gfx_cs_y[i] = 0;
    global.gfx_cs_br[i] = 0;
}
