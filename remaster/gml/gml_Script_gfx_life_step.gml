// DEADBOLT: Noir Remaster - per-frame update (oGfxEnv Step_0).
// Reads vanilla state only through with() (verified in decomp/CodeEntries):
//  - Enemy/oP Destroy -> spawn_ragdoll: torso = oPhysBody (pPhys, physics), body.blood_type = victim's blood_type.
//    Dogs -> spawn_ragdoll_dog: two oPhysDogBody (pPhys default blood_type 1). Gibbed torso (hp <= 0) destroys itself.
//  - blood_type (init_default = 1): 3 bone dust (skeletons), 4 ash (oni), 5 black (oP), -1 none; blood_decal skips
//    everything when !global.gore_on.
//  - pEnemy children run init_ai -> init_default (hp, blood_type); facing is image_xscale (draw_ai).
if (!global.gfx_on)
    exit;
global.gfx_lf_frame++;
var tfr = global.gfx_lf_frame;
var tq, tj;
// A. Pools widen over 240 frames (ease-out), then stay until room/floor change
for (tj = 0; tj < global.gfx_lf_p_max; tj++)
{
    if (global.gfx_lf_p_on[tj] && global.gfx_lf_p_t[tj] < 240)
    {
        global.gfx_lf_p_t[tj] += 1;
        var tk = global.gfx_lf_p_t[tj] / 240;
        global.gfx_lf_p_w[tj] = 3 + ((global.gfx_lf_p_wm[tj] - 3) * (1 - sqr(1 - tk)));
    }
}
// B. Watch ragdoll torsos every 4 frames: once still for ~24 frames over a floor, lay a pool on the floor line
if (global.gfx_vfx && global.gore_on && (tfr mod 4) == 0)
{
    var tkmax = global.gfx_lf_k_max;
    for (tj = 0; tj < tkmax; tj++)
        if (global.gfx_lf_k_id[tj] != noone && !instance_exists(global.gfx_lf_k_id[tj]))
            global.gfx_lf_k_id[tj] = noone;
    with (pPhys)
    {
        if (object_index == oPhysBody || object_index == oPhysDogBody)
        {
            var tki = -1;
            for (var tkj = 0; tkj < tkmax && tki < 0; tkj++)
                if (global.gfx_lf_k_id[tkj] == id)
                    tki = tkj;
            if (tki < 0)
            {
                tki = global.gfx_lf_k_i;
                global.gfx_lf_k_i = (tki + 1) mod tkmax;
                global.gfx_lf_k_id[tki] = id;
                global.gfx_lf_k_st[tki] = 0;
                global.gfx_lf_k_done[tki] = (blood_type == 3 || blood_type == -1);
            }
            if (!global.gfx_lf_k_done[tki])
            {
                if ((abs(phy_speed_x) + abs(phy_speed_y)) < 0.35)
                    global.gfx_lf_k_st[tki] += 4;
                else
                    global.gfx_lf_k_st[tki] = 0;
                if (global.gfx_lf_k_st[tki] >= 24)
                {
                    var tbx = round(x);
                    var tfy = -1;
                    if (!position_meeting(tbx, y, pB))
                        for (var tu = 1; tu <= 14 && tfy < 0; tu++)
                            if (position_meeting(tbx, round(y) + tu, pB))
                                tfy = round(y) + tu;
                    if (tfy >= 0)
                    {
                        global.gfx_lf_k_done[tki] = 1;
                        // a second torso (dog) or a body landing on a pool feeds the existing one instead
                        var tmerged = 0;
                        for (var tpm = 0; tpm < global.gfx_lf_p_max && !tmerged; tpm++)
                        {
                            if (global.gfx_lf_p_on[tpm] && global.gfx_lf_p_y[tpm] == tfy && abs(global.gfx_lf_p_x[tpm] - tbx) < 10)
                            {
                                global.gfx_lf_p_wm[tpm] = min(24, global.gfx_lf_p_wm[tpm] + 4);
                                if (global.gfx_lf_p_t[tpm] >= 240)
                                    global.gfx_lf_p_t[tpm] = 200;
                                tmerged = 1;
                            }
                        }
                        if (!tmerged)
                        {
                            var tcol = make_color_rgb(92, 6, 10); // arterial crimson (0/1/2)
                            if (blood_type == 5)
                                tcol = make_color_rgb(34, 22, 40); // black ichor: charcoal-violet
                            else if (blood_type == 4)
                                tcol = make_color_rgb(40, 38, 40); // oni ash
                            tq = global.gfx_lf_p_i;
                            global.gfx_lf_p_i = (tq + 1) mod global.gfx_lf_p_max;
                            global.gfx_lf_p_on[tq] = 1;
                            global.gfx_lf_p_x[tq] = tbx;
                            global.gfx_lf_p_y[tq] = tfy;
                            global.gfx_lf_p_t[tq] = 0;
                            global.gfx_lf_p_w[tq] = 3;
                            global.gfx_lf_p_wm[tq] = random_range(14, 22);
                            global.gfx_lf_p_c[tq] = tcol;
                            global.gfx_lf_p_seed[tq] = random(100);
                            global.gfx_lf_p_lw[tq] = -1;
                        }
                    }
                    else if (global.gfx_lf_k_st[tki] > 240)
                        global.gfx_lf_k_done[tki] = 1; // resting on something that isn't floor
                }
            }
        }
    }
}
// C. Breath puffs drift forward and up, slowing
for (tj = 0; tj < global.gfx_lf_b_max; tj++)
{
    if (global.gfx_lf_b_t[tj] > 0)
    {
        global.gfx_lf_b_t[tj] -= 1;
        global.gfx_lf_b_x[tj] += global.gfx_lf_b_vx[tj];
        global.gfx_lf_b_y[tj] += global.gfx_lf_b_vy[tj];
        global.gfx_lf_b_vx[tj] *= 0.965;
        global.gfx_lf_b_vy[tj] -= 0.003;
    }
}
// D. Exhales: oP and living, breathing pEnemy on screen, every 144..215 frames staggered by id, in cold air
if (!global.gfx_weather)
    exit;
var tvx1 = view_xview[0] - 8;
var tvy1 = view_yview[0] - 8;
var tvx2 = view_xview[0] + view_wview[0] + 8;
var tvy2 = view_yview[0] + view_hview[0] + 40;
var tmis = (room == global.mission_room);
var tunder = (tmis && global.background_type == 4); // sewers: no sky, no wallpaper, not outdoors
// hard-mode storm only exists where oGfxEnv runs it (mission room with a sky)
var tcold_all = (global.hard_mode && tmis && !tunder);
if (tmis && (global.background_type == 3 || string_pos("lv3_", string_lower(global.current_room_string)) == 1))
    tcold_all = 1;
var tlamps = !global.gfx_ext_active;
var tmoon = make_color_rgb(170, 186, 208);
for (var tpass = 0; tpass < 2; tpass++)
{
    var tobj = oP;
    if (tpass == 1)
        tobj = pEnemy;
    with (tobj)
    {
        if (hp > 0 && visible && blood_type != 3 && x > tvx1 && x < tvx2 && y > tvy1 && y < tvy2)
        {
            var tper = 144 + ((id * 7) mod 72);
            if (((tfr + (id * 13)) mod tper) == 0)
            {
                var tcold = tcold_all;
                if (!tcold && !tunder)
                    tcold = (collision_point(x, y - 16, oWallpaper, false, true) == noone);
                if (tcold)
                {
                    var tfs = sign(image_xscale);
                    if (tfs == 0)
                        tfs = 1;
                    var tmx = x + (3 * tfs);
                    var tmy = y - 26;
                    if (object_index == oDog1)
                    {
                        tmx = x + (11 * tfs);
                        tmy = y - 14;
                    }
                    // tint: strongest base-game lamp within 140px, else cool moonlight
                    var tbc = tmoon;
                    var tbw = 0;
                    if (tlamps)
                    {
                        with (oGfxEnv)
                        {
                            for (var tl = 0; tl < lamp_n; tl++)
                            {
                                var tldx = lamp_x[tl] - tmx;
                                var tldy = lamp_y[tl] - tmy;
                                if (abs(tldx) < 140 && abs(tldy) < 140)
                                {
                                    var tlw = lamp_br[tl] * sqr(1 - min(1, sqrt((tldx * tldx) + (tldy * tldy)) / 140));
                                    if (tlw > tbw)
                                    {
                                        tbw = tlw;
                                        tbc = lamp_col[tl];
                                    }
                                }
                            }
                        }
                        tbc = merge_colour(tmoon, tbc, min(0.7, tbw));
                    }
                    var tba = 0.14;
                    if (object_index == oP)
                        tba = 0.11; // Death barely exhales
                    var thv = 0;
                    if (abs(hsp) < 4)
                        thv = hsp * 0.5;
                    repeat (2)
                    {
                        tq = global.gfx_lf_b_i;
                        global.gfx_lf_b_i = (tq + 1) mod global.gfx_lf_b_max;
                        global.gfx_lf_b_tm[tq] = irandom_range(45, 65);
                        global.gfx_lf_b_t[tq] = global.gfx_lf_b_tm[tq];
                        global.gfx_lf_b_x[tq] = tmx + random_range(-1, 1);
                        global.gfx_lf_b_y[tq] = tmy + random_range(-1, 1);
                        global.gfx_lf_b_vx[tq] = (tfs * random_range(0.22, 0.45)) + thv;
                        global.gfx_lf_b_vy[tq] = -random_range(0.03, 0.12);
                        global.gfx_lf_b_r[tq] = random_range(1.2, 2);
                        global.gfx_lf_b_a[tq] = tba;
                        global.gfx_lf_b_c[tq] = tbc;
                    }
                }
            }
        }
    }
}
