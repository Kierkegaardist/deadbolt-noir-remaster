// Queue a live light for this frame's cast shadows. argument0 = x, argument1 = y, argument2 = brightness (0..1).
// Push every frame before gfx_cshad_draw runs; the queue is cleared at the end of gfx_cshad_draw.
if (global.gfx_cs_n < global.gfx_cs_max)
{
    var tn = global.gfx_cs_n;
    global.gfx_cs_x[tn] = argument0;
    global.gfx_cs_y[tn] = argument1;
    global.gfx_cs_br[tn] = argument2;
    global.gfx_cs_n = tn + 1;
}
