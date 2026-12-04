// oGfxEnv scope. One-time scan of the room's architecture (called by gfx_arch_step when room or oB count changes).
// Bakes: interior AO strips & corner pockets (oB faces backed by oWallpaper), doorway frames (oDoor1..4),
// ceiling trim (beams, damp stains, cracks), pendulum lamps and sagging cables between them.
global.gfx_arch_room = room;
global.gfx_arch_nb = instance_number(oB);
global.gfx_ao_n = 0;
global.gfx_trim_n = 0;
global.gfx_sw_n = 0;
global.gfx_cab_n = 0;
// Per-mission skyline seed from the level file name (stable across retries of the same mission)
var tsd = 1.37;
var trs = global.current_room_string;
var trl = min(16, string_length(trs));
for (var ci = 1; ci <= trl; ci++)
    tsd += ord(string_char_at(trs, ci)) * 0.0137 * ci;
global.gfx_sky_seed = tsd;
// 1. INTERIOR AO STRIPS: walk each open face of every oB in 8px samples; a sample counts when the space
// 3px outside the face is not solid and has wallpaper behind it (interiors only, never open sky).
with (oB)
{
    var tl = bbox_left;
    var tr = bbox_right + 1;
    var tt = bbox_top;
    var tb = bbox_bottom + 1;
    for (var tf = 0; tf < 4; tf++)
    {
        // f0 bottom face (ceiling), f1 top face (floor), f2 left face, f3 right face
        var ta0 = tl;
        var ta1 = tr;
        var tfix = tb;
        var tdx = 0;
        var tdy = 3;
        if (tf == 1)
        {
            tfix = tt;
            tdy = -3;
        }
        else if (tf >= 2)
        {
            ta0 = tt;
            ta1 = tb;
            tdy = 0;
            tfix = tl;
            tdx = -3;
            if (tf == 3)
            {
                tfix = tr;
                tdx = 3;
            }
        }
        var trun = -1;
        var tp = ta0 + 4;
        while (tp < (ta1 + 8))
        {
            var tok = 0;
            if (tp < ta1)
            {
                var tsx = tp;
                var tsy = tfix + tdy;
                if (tf >= 2)
                {
                    tsx = tfix + tdx;
                    tsy = tp;
                }
                if (collision_point(tsx, tsy, oB, false, true) == noone && collision_point(tsx, tsy, oBDoor, false, true) == noone && collision_point(tsx, tsy, oWallpaper, false, true) != noone)
                    tok = 1;
            }
            if (tok && trun < 0)
                trun = tp - 4;
            if (!tok && trun >= 0)
            {
                var tend = min(tp - 4, ta1);
                if (global.gfx_ao_n < global.gfx_ao_max && (tend - trun) >= 4)
                {
                    var tn = global.gfx_ao_n;
                    global.gfx_ao_k[tn] = tf;
                    global.gfx_ao_a1[tn] = trun;
                    global.gfx_ao_a2[tn] = tend;
                    global.gfx_ao_c[tn] = tfix;
                    global.gfx_ao_n++;
                    // Corner pockets where a ceiling/floor run butts into a solid wall
                    if (tf <= 1)
                    {
                        for (var te = 0; te < 2; te++)
                        {
                            var tex = trun - 2;
                            var tsg = 1;
                            if (te == 1)
                            {
                                tex = tend + 2;
                                tsg = -1;
                            }
                            if (global.gfx_ao_n < global.gfx_ao_max && collision_point(tex, tfix + tdy, oB, false, true) != noone)
                            {
                                var tcn = global.gfx_ao_n;
                                global.gfx_ao_k[tcn] = 4 + tf;
                                global.gfx_ao_a1[tcn] = tex + (2 * tsg);
                                global.gfx_ao_a2[tcn] = tsg;
                                global.gfx_ao_c[tcn] = tfix;
                                global.gfx_ao_n++;
                            }
                        }
                    }
                    // Ceiling trim on long interior ceiling runs (deterministic per position)
                    if (tf == 0 && (tend - trun) >= 48)
                    {
                        var tlen = tend - trun;
                        var tbeams = floor(tlen / 112);
                        for (var tbi = 1; tbi <= tbeams; tbi++)
                        {
                            if (global.gfx_trim_n < global.gfx_trim_max)
                            {
                                var tti = global.gfx_trim_n;
                                global.gfx_trim_k[tti] = 0;
                                global.gfx_trim_x[tti] = round(trun + ((tlen * tbi) / (tbeams + 1)));
                                global.gfx_trim_y[tti] = tfix;
                                global.gfx_trim_s[tti] = 0;
                                global.gfx_trim_n++;
                            }
                        }
                        var th1 = abs(frac(sin((trun * 12.9898) + (tfix * 78.233)) * 43758.5453));
                        var th2 = abs(frac(sin((tend * 39.3468) + (tfix * 11.135)) * 24634.6345));
                        if (th1 < 0.45 && global.gfx_trim_n < global.gfx_trim_max)
                        {
                            var tsi = global.gfx_trim_n;
                            global.gfx_trim_k[tsi] = 1;
                            global.gfx_trim_x[tsi] = round(trun + 10 + (th2 * (tlen - 20)));
                            global.gfx_trim_y[tsi] = tfix;
                            global.gfx_trim_s[tsi] = th1 + th2;
                            global.gfx_trim_n++;
                        }
                        if (th2 < 0.35 && global.gfx_trim_n < global.gfx_trim_max)
                        {
                            var tki = global.gfx_trim_n;
                            global.gfx_trim_k[tki] = 2;
                            global.gfx_trim_x[tki] = trun + 3;
                            if (th1 > 0.5)
                                global.gfx_trim_x[tki] = tend - 3;
                            global.gfx_trim_y[tki] = tfix;
                            global.gfx_trim_s[tki] = (th1 * 7) + th2;
                            global.gfx_trim_n++;
                        }
                    }
                }
                trun = -1;
            }
            tp += 8;
        }
    }
}
// 2. DOORWAY FRAMES (vanilla door origin = hinge x, floor y)
for (var tdi = 0; tdi < 4; tdi++)
{
    var tdo = oDoor1;
    if (tdi == 1)
        tdo = oDoor2;
    else if (tdi == 2)
        tdo = oDoor3;
    else if (tdi == 3)
        tdo = oDoor4;
    with (tdo)
    {
        if (global.gfx_ao_n < global.gfx_ao_max)
        {
            var tdn = global.gfx_ao_n;
            global.gfx_ao_k[tdn] = 6;
            global.gfx_ao_a1[tdn] = y - abs(sprite_height);
            global.gfx_ao_a2[tdn] = y;
            global.gfx_ao_c[tdn] = x;
            global.gfx_ao_n++;
        }
    }
}
// 3. PENDULUM LAMPS: anchor at the ceiling mount, bulb where the vanilla light sits.
for (var tli = 0; tli < 9; tli++)
{
    var tlo = oPendantLight1;
    var tbo = -1;   // bulb offset below anchor (-1 = sprite height)
    var tao = 0;    // anchor offset from y
    if (tli == 1)
        tlo = oWarehouseLight1;
    else if (tli == 2)
    {
        tlo = oCandleHang1;
        tbo = 20;
        tao = -12;
    }
    else if (tli >= 3)
    {
        tbo = 8;
        tlo = oLightfixture1;
        if (tli == 4)
            tlo = oLightfixture2;
        else if (tli == 5)
            tlo = oLightfixture3;
        else if (tli == 6)
            tlo = oLightfixture4;
        else if (tli == 7)
            tlo = oLightfixture5;
        else if (tli == 8)
            tlo = oLightfixture6;
    }
    with (tlo)
    {
        if (global.gfx_sw_n < global.gfx_sw_max)
        {
            var tsn = global.gfx_sw_n;
            var tln = tbo;
            if (tln < 0)
                tln = abs(sprite_height);
            global.gfx_sw_id[tsn] = id;
            global.gfx_sw_ax[tsn] = x;
            global.gfx_sw_ay[tsn] = y + tao;
            global.gfx_sw_len[tsn] = max(4, tln - tao);
            global.gfx_sw_bx[tsn] = x;
            global.gfx_sw_by[tsn] = y + tln;
            global.gfx_sw_ang[tsn] = 0;
            global.gfx_sw_vel[tsn] = 0;
            global.gfx_sw_amax[tsn] = 3;   // flush ceiling mounts barely rock
            if ((tln - tao) >= 16)
                global.gfx_sw_amax[tsn] = 8;
            if ((tln - tao) >= 30)
                global.gfx_sw_amax[tsn] = 18;
            global.gfx_sw_x[tsn] = 0;
            global.gfx_sw_y[tsn] = 0;
            global.gfx_sw_n++;
        }
    }
}
// 4. SAGGING CABLES: fixture -> nearest fixture to the right on the same ceiling (clear line), else -> nearest wall.
var tnn = global.gfx_cab_nodes;
var tswn = global.gfx_sw_n;
for (var ti = 0; ti < tswn; ti++)
{
    if (global.gfx_cab_n < global.gfx_cab_max)
    {
        var tax = global.gfx_sw_ax[ti];
        var tay = global.gfx_sw_ay[ti];
        var tbx = -1;
        var tbest = 201;
        for (var tj = 0; tj < tswn; tj++)
        {
            var tddx = global.gfx_sw_ax[tj] - tax;
            if (tj != ti && abs(global.gfx_sw_ay[tj] - tay) <= 3 && tddx >= 40 && tddx < tbest)
            {
                tbest = tddx;
                tbx = global.gfx_sw_ax[tj];
            }
        }
        if (tbx >= 0 && collision_line(tax, tay + 3, tbx, tay + 3, oB, false, true) != noone)
            tbx = -1;
        if (tbx < 0 && (ti mod 2) == 0)
        {
            // No partner: run to the wall on the right if one is within 120px (8px steps)
            var twx = tax + 16;
            while (twx <= (tax + 120) && tbx < 0)
            {
                if (collision_point(twx, tay + 2, oB, false, true) != noone)
                    tbx = twx - 8;
                twx += 8;
            }
            if (tbx >= 0 && (tbx - tax) < 32)
                tbx = -1;
        }
        if (tbx >= 0)
        {
            var tc = global.gfx_cab_n;
            var tspan = tbx - tax;
            global.gfx_cab_seg[tc] = (tspan * 1.035) / (tnn - 1);
            var tsag = sqrt(0.375 * tspan * (tspan * 0.035));
            for (var tk = 0; tk < tnn; tk++)
            {
                var tu = tk / (tnn - 1);
                var tci = (tc * tnn) + tk;
                global.gfx_cab_px[tci] = tax + (tspan * tu);
                global.gfx_cab_py[tci] = tay + 1 + (4 * tsag * tu * (1 - tu));
                global.gfx_cab_ox[tci] = global.gfx_cab_px[tci];
                global.gfx_cab_oy[tci] = global.gfx_cab_py[tci];
            }
            global.gfx_cab_n++;
        }
    }
}
