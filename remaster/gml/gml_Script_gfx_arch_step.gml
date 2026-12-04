// oGfxEnv Step_0 scope, once per frame. (Re)bakes architecture after a room load, then steps pendulum lamps,
// Verlet ceiling cables, fluid smoke displacement, and the Reaper coat hem. Never touches vanilla instances.
if (!global.gfx_on || global.gfx_ext_active)
    exit;
if ((global.gfx_arch_room != room || global.gfx_arch_nb != instance_number(oB)) && !instance_exists(oLoadRoom))
    gfx_arch_bake();
var vx1 = view_xview[0] - 200;
var vy1 = view_yview[0] - 200;
var vx2 = view_xview[0] + view_wview[0] + 200;
var vy2 = view_yview[0] + view_hview[0] + 200;
// Rising edges: a fresh gunshot, and a fresh recoil/explosion kick
var tshot = (global.gfx_muzzle_t > global.gfx_arch_mt_prev);
global.gfx_arch_mt_prev = global.gfx_muzzle_t;
var tkick = 0;
if (global.gfx_kick > 0.15 && global.gfx_kick > (global.gfx_arch_kick_prev + 0.04))
    tkick = global.gfx_kick;
global.gfx_arch_kick_prev = global.gfx_kick;
var tmx = global.gfx_muzzle_x;
var tmy = global.gfx_muzzle_y;
var tpe = 0;
var tpx = 0;
var tpy = 0;
var tph = 0;
var tpv = 0;
var tpxs = 1;
var tpcr = 0;
var tprol = 0;
with (oP)
{
    if (!tpe)
    {
        tpe = 1;
        tpx = x;
        tpy = y;
        tph = hsp;
        tpv = vsp;
        tpxs = image_xscale;
        tpcr = crouching;
        tprol = rolling;
    }
}
// 1. PENDULUM LAMPS (angle in degrees, 0 = hanging straight down, + = bulb swings right)
for (var i = 0; i < global.gfx_sw_n; i++)
{
    var tbx = global.gfx_sw_bx[i];
    var tby = global.gfx_sw_by[i];
    if (instance_exists(global.gfx_sw_id[i]) && tbx > vx1 && tbx < vx2 && tby > vy1 && tby < vy2)
    {
        var ta = global.gfx_sw_ang[i];
        var tv = global.gfx_sw_vel[i];
        var tlen = global.gfx_sw_len[i];
        // Gravity restoring torque (short mounts treated as 36px so they rock, not buzz) + faint draught
        tv -= (0.2 / max(36, tlen)) * sin(degtorad(ta)) * 57.29578;
        tv += sin((current_time / 1700) + (i * 1.3)) * 0.0012;
        if (tshot)
        {
            var tmd = point_distance(tmx, tmy, tbx, tby);
            if (tmd < 220)
            {
                var tms = sign(tbx - tmx);
                if (tms == 0)
                    tms = 1;
                tv += tms * (1 - (tmd / 220)) * 1.1;
            }
        }
        if (tkick > 0)
            tv += random_range(-1, 1) * tkick * 2.2;
        if (tpe && abs(tph) > 1.5)
        {
            var tpd = abs(tpx - tbx);
            if (tpd < 70 && tby > (tpy - 90) && tby < (tpy + 8))
                tv += sign(tph) * 0.022 * (1 - (tpd / 70));
        }
        tv *= 0.992;
        ta += tv;
        var tam = global.gfx_sw_amax[i];
        if (ta > tam)
        {
            ta = tam;
            tv *= -0.35;
        }
        else if (ta < -tam)
        {
            ta = -tam;
            tv *= -0.35;
        }
        global.gfx_sw_ang[i] = ta;
        global.gfx_sw_vel[i] = tv;
        global.gfx_sw_x[i] = lengthdir_x(tlen, 270 + ta);
        global.gfx_sw_y[i] = lengthdir_y(tlen, 270 + ta) - tlen;
        if (global.gfx_sw_id[i].object_index == oPendantLight1)
            global.gfx_sw_id[i].image_angle = ta;
    }
}
// 2. VERLET CEILING CABLES (end nodes pinned)
var tnn = global.gfx_cab_nodes;
for (var c = 0; c < global.gfx_cab_n; c++)
{
    var tc0 = c * tnn;
    var tcx = global.gfx_cab_px[tc0];
    if (tcx > vx1 && tcx < vx2 && global.gfx_cab_py[tc0] > vy1 && global.gfx_cab_py[tc0] < vy2)
    {
        for (var k = 1; k < (tnn - 1); k++)
        {
            var ti = tc0 + k;
            var tnx = global.gfx_cab_px[ti];
            var tny = global.gfx_cab_py[ti];
            var tvx = (tnx - global.gfx_cab_ox[ti]) * 0.985;
            var tvy = (tny - global.gfx_cab_oy[ti]) * 0.985;
            global.gfx_cab_ox[ti] = tnx;
            global.gfx_cab_oy[ti] = tny;
            tnx += tvx;
            tny += tvy + 0.12;
            if (tshot)
            {
                var tcd = point_distance(tmx, tmy, tnx, tny);
                if (tcd < 160)
                {
                    var tcdir = point_direction(tmx, tmy, tnx, tny);
                    tnx += lengthdir_x((1 - (tcd / 160)) * 1.6, tcdir);
                    tny += lengthdir_y((1 - (tcd / 160)) * 1.6, tcdir);
                }
            }
            if (tkick > 0)
            {
                tnx += random_range(-1, 1) * tkick * 1.4;
                tny += random_range(-1, 1) * tkick * 0.8;
            }
            if (tpe && abs(tph) > 1.5 && abs(tnx - tpx) < 24 && tny > (tpy - 72) && tny < tpy)
                tnx += tph * 0.06;
            global.gfx_cab_px[ti] = tnx;
            global.gfx_cab_py[ti] = tny;
        }
        var tseg = global.gfx_cab_seg[c];
        for (var it = 0; it < 3; it++)
        {
            for (var k2 = 0; k2 < (tnn - 1); k2++)
            {
                var ta1 = tc0 + k2;
                var tb1 = ta1 + 1;
                var tdx = global.gfx_cab_px[tb1] - global.gfx_cab_px[ta1];
                var tdy = global.gfx_cab_py[tb1] - global.gfx_cab_py[ta1];
                var tdd = max(0.001, sqrt((tdx * tdx) + (tdy * tdy)));
                var tdf = (tdd - tseg) / tdd;
                if (k2 == 0)
                {
                    global.gfx_cab_px[tb1] -= tdx * tdf;
                    global.gfx_cab_py[tb1] -= tdy * tdf;
                }
                else if (k2 == (tnn - 2))
                {
                    global.gfx_cab_px[ta1] += tdx * tdf;
                    global.gfx_cab_py[ta1] += tdy * tdf;
                }
                else
                {
                    global.gfx_cab_px[ta1] += tdx * tdf * 0.5;
                    global.gfx_cab_py[ta1] += tdy * tdf * 0.5;
                    global.gfx_cab_px[tb1] -= tdx * tdf * 0.5;
                    global.gfx_cab_py[tb1] -= tdy * tdf * 0.5;
                }
            }
        }
    }
}
// 3. FLUID SMOKE DISPLACEMENT: movers (oP, moving pEnemy) and oBullet1 segments push nearby puffs outward
// with a vortex swirl whose spin flips on each side of the path, so smoke parts and curls in the wake.
if (global.gfx_vfx)
{
    var tsmx;
    var tsmy;
    var tsmvx;
    var tsmvy;
    var tsmn = 0;
    tsmx[0] = 0;
    tsmy[0] = 0;
    tsmvx[0] = 0;
    tsmvy[0] = 0;
    with (oP)
    {
        if (tsmn < 24 && (abs(hsp) + abs(vsp)) > 0.3 && x > vx1 && x < vx2 && y > vy1 && y < vy2)
        {
            tsmx[tsmn] = x;
            tsmy[tsmn] = y - 16;
            tsmvx[tsmn] = hsp;
            tsmvy[tsmn] = vsp;
            tsmn++;
        }
    }
    with (pEnemy)
    {
        if (tsmn < 24 && (abs(hsp) + abs(vsp)) > 0.3 && x > vx1 && x < vx2 && y > vy1 && y < vy2)
        {
            tsmx[tsmn] = x;
            tsmy[tsmn] = y - 16;
            tsmvx[tsmn] = hsp;
            tsmvy[tsmn] = vsp;
            tsmn++;
        }
    }
    var tbn = instance_number(oBullet1);
    for (var s = 0; s < global.gfx_smk_max; s++)
    {
        if (global.gfx_smk_t[s] > 0)
        {
            var tsx = global.gfx_smk_x[s];
            var tsy = global.gfx_smk_y[s];
            var tsvx = global.gfx_smk_vx[s];
            var tsvy = global.gfx_smk_vy[s];
            for (var m = 0; m < tsmn; m++)
            {
                var tox = tsx - tsmx[m];
                var toy = tsy - tsmy[m];
                var tod = sqrt((tox * tox) + (toy * toy));
                if (tod < 34 && tod > 0.01)
                {
                    var tof = 1 - (tod / 34);
                    var tonx = tox / tod;
                    var tony = toy / tod;
                    var tosg = sign((tsmvx[m] * tony) - (tsmvy[m] * tonx));
                    if (tosg == 0)
                        tosg = 1;
                    tsvx += ((tonx * 0.25) + (tsmvx[m] * 0.12) - (tony * 0.18 * tosg)) * tof;
                    tsvy += ((tony * 0.25) + (tsmvy[m] * 0.12) + (tonx * 0.18 * tosg)) * tof;
                }
            }
            if (tbn > 0)
            {
                with (oBullet1)
                {
                    var tex = x - xprevious;
                    var tey = y - yprevious;
                    var tel = max(0.001, (tex * tex) + (tey * tey));
                    var teu = clamp((((tsx - xprevious) * tex) + ((tsy - yprevious) * tey)) / tel, 0, 1);
                    var tqx = tsx - (xprevious + (tex * teu));
                    var tqy = tsy - (yprevious + (tey * teu));
                    var tqd = sqrt((tqx * tqx) + (tqy * tqy));
                    if (tqd < 34 && tqd > 0.01)
                    {
                        var tqf = 1 - (tqd / 34);
                        var tql = sqrt(tel);
                        var tqsg = sign((tex * tqy) - (tey * tqx));
                        if (tqsg == 0)
                            tqsg = 1;
                        tsvx += (((tqx / tqd) * 0.9) + ((tex / tql) * 0.6) - ((tqy / tqd) * 0.4 * tqsg)) * tqf;
                        tsvy += (((tqy / tqd) * 0.9) + ((tey / tql) * 0.6) + ((tqx / tqd) * 0.4 * tqsg)) * tqf;
                    }
                }
            }
            global.gfx_smk_vx[s] = clamp(tsvx, -2.5, 2.5);
            global.gfx_smk_vy[s] = clamp(tsvy, -2.5, 2.5);
        }
    }
}
