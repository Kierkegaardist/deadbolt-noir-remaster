// oGfxPost Step_0: Handles [F9] Classic/Remastered, [F8] Split-Screen Wipe, [F10] Remaster Menu,
// pooled gunsmoke & flash timers, and smooth per-chapter / per-room film grade easing.
if (keyboard_check_pressed(vk_f9))
{
    global.gfx_on = !global.gfx_on;
    gfx_config_save();
    note_t = 120;
    if (global.gfx_on)
        note_msg = "NOIR REMASTER: ON  (" + global.gfx_preset_name[global.gfx_preset] + ")   [F10] CONFIG";
    else
    {
        note_msg = "NOIR REMASTER: CLASSIC  [F9]";
        global.gfx_split = 0;
        with (oPendantLight1) image_angle = 0;
        event_user(0);
    }
}
if (keyboard_check_pressed(vk_f8) && global.gfx_on)
{
    global.gfx_split = !global.gfx_split;
    note_t = 120;
    if (global.gfx_split)
        note_msg = "SPLIT-SCREEN COMPARE: ON  (HOLD F8 + MOUSE OR [ / ])";
    else
        note_msg = "SPLIT-SCREEN COMPARE: OFF";
}
if (global.gfx_split && global.gfx_on)
{
    if (keyboard_check(vk_f8))
        global.gfx_split_x = clamp((mouse_x - view_xview[0]) / max(1, view_wview[0]), 0.08, 0.92);
    if (keyboard_check(219))
        global.gfx_split_x = max(0.08, global.gfx_split_x - 0.015);
    if (keyboard_check(221))
        global.gfx_split_x = min(0.92, global.gfx_split_x + 0.015);
}
if (keyboard_check_pressed(vk_f10))
{
    menu_open = !menu_open;
    if (!menu_open)
        gfx_config_save();
}
if (menu_open)
    gfx_menu_step();
if (note_t > 0)
    note_t--;
// Decay transient visual timers & step pooled volumetric gunsmoke
global.gfx_flash_l = max(0, global.gfx_flash_l - 0.055);
global.gfx_kick = max(0, global.gfx_kick - 0.09);
global.gfx_muzzle_t = max(0, global.gfx_muzzle_t - 1);
for (var gpi = 0; gpi < global.gfx_pl_max; gpi++)
    if (global.gfx_pl_t[gpi] > 0)
        global.gfx_pl_t[gpi]--;
for (var gsi = 0; gsi < global.gfx_smk_max; gsi++)
{
    if (global.gfx_smk_t[gsi] > 0)
    {
        global.gfx_smk_t[gsi]--;
        global.gfx_smk_x[gsi] += global.gfx_smk_vx[gsi] + (sin((current_time / 240) + gsi) * 0.08);
        global.gfx_smk_y[gsi] += global.gfx_smk_vy[gsi];
        global.gfx_smk_vx[gsi] *= 0.95;
        global.gfx_smk_vy[gsi] = lerp(global.gfx_smk_vy[gsi], -0.22, 0.06);
        global.gfx_smk_r[gsi] += 0.14;
    }
}
if (!global.gfx_on || global.gfx_ext_active)
    exit;
// --- HANDCRAFTED VANILLA CHAPTER & ROOM FILM GRADES ---
// Default (Chapter 1 Zombies / Urban Tenements): warm tungsten amber highlights over slate-indigo shadows
var ttr = 1.0;   var ttg = 0.96;  var ttb = 0.89;
var tlr = 0.010; var tlg = 0.012; var tlb = 0.036;
var tk = 0.20;
var tvig = 0.24;
var tb1 = 0.56;  var tb2 = 0.32;
var tbr = 1.0;   var tbg = 0.88;  var tbb = 0.68;
var tsr = 1.0;   var tsg = 0.82;  var tsb = 0.58;
var tst = 0.26;
var tdes = 0;
var tnoir = 0;
if (room == rm_main)
{
    // Main Menu: sleek cobalt-noir with rich subtle bloom
    ttr = 0.94; ttg = 0.96; ttb = 1.0;
    tlr = 0.008; tlg = 0.014; tlb = 0.034;
    tk = 0.24; tvig = 0.38;
    tb1 = 0.52; tb2 = 0.34;
    tbr = 0.92; tbg = 0.94; tbb = 1.0;
    tsr = 0.72; tsg = 0.86; tsb = 1.0; tst = 0.28;
}
else if (room == rm_apt)
{
    // The Apartment: warm hearth glow scaling with fireplace flame_level over rainy indigo night
    var tflm = clamp(global.flame_level, 0, 1.3);
    ttr = 1.0;
    ttg = lerp(0.94, 0.91, clamp(tflm, 0, 1));
    ttb = lerp(0.88, 0.78, clamp(tflm, 0, 1));
    tlr = lerp(0.010, 0.022, clamp(tflm, 0, 1));
    tlg = 0.012;
    tlb = lerp(0.038, 0.028, clamp(tflm, 0, 1));
    tk = 0.24; tvig = 0.38;
    tb1 = 0.58 + (0.14 * clamp(tflm, 0, 1));
    tb2 = 0.36 + (0.12 * clamp(tflm, 0, 1));
    tbr = 1.0; tbg = 0.78; tbb = 0.46;
    tsr = 1.0; tsg = 0.74; tsb = 0.42; tst = 0.24;
}
else if (room == global.mission_room)
{
    var trs = string_lower(global.current_room_string);
    if (global.background_type == 4)
    {
        // Astral / Finale (bgGodClouds): ethereal alabaster-gold & celestial indigo
        ttr = 0.95; ttg = 0.96; ttb = 1.0;
        tlr = 0.016; tlg = 0.018; tlb = 0.044;
        tk = 0.26; tvig = 0.36;
        tb1 = 0.68; tb2 = 0.48;
        tbr = 1.0; tbg = 0.94; tbb = 0.82;
        tsr = 0.85; tsg = 0.92; tsb = 1.0; tst = 0.34;
    }
    else if (global.background_type == 3 || string_pos("lv3_", trs) == 1)
    {
        // Chapter 3 Skeletons / Harbor Docks: cold sodium-teal & damp steel with amber highlights
        ttr = 0.88; ttg = 0.97; ttb = 1.0;
        tlr = 0.004; tlg = 0.024; tlb = 0.036;
        tk = 0.26; tvig = 0.38;
        tb1 = 0.58; tb2 = 0.38;
        tbr = 0.96; tbg = 0.74; tbb = 0.48;
        tsr = 0.45; tsg = 0.90; tsb = 1.0; tst = 0.30;
    }
    else if (string_pos("lv2_", trs) == 1)
    {
        // Chapter 2 Vampires / Neon Nightclubs: velvet violet shadows, crimson-magenta bloom & wide streaks
        ttr = 1.0; ttg = 0.89; ttb = 0.96;
        tlr = 0.026; tlg = 0.004; tlb = 0.036;
        tk = 0.25; tvig = 0.36;
        tb1 = 0.72; tb2 = 0.42;
        tbr = 1.0; tbg = 0.48; tbb = 0.76;
        tsr = 1.0; tsg = 0.38; tsb = 0.66; tst = 0.38;
    }
    // Power cut in vanilla stealth mission: deepen contrast, shift colder moonlight shadows
    if (!global.power_on)
    {
        ttr *= 0.88; ttg *= 0.94; ttb = min(1, ttb * 1.05);
        tlr *= 0.5; tlg = max(tlr, 0.012); tlb = max(tlb, 0.044);
        tk += 0.06;
        tvig += 0.08;
    }
    // Hard mode rainstorm adds slightly richer haze & cool storm push
    if (global.hard_mode)
    {
        tb2 += 0.08;
        tlb += 0.008;
    }
}
// Apply visual preset overrides ([F10] Remaster Config)
if (global.gfx_preset == 1)
{
    // NEON OVERDRIVE: higher bloom, vivid streaks, deeper shadows
    tk += 0.08;
    tb1 *= 1.32;
    tb2 *= 1.28;
    tst *= 1.45;
    tvig += 0.04;
}
else if (global.gfx_preset == 2)
{
    // SIN CITY NOIR: shd_noir cold monochrome preserving vivid crimson blood & red neon!
    tnoir = 0.86;
    tk += 0.14;
    tvig += 0.10;
    tb1 *= 0.85;
    tst *= 1.15;
}
else if (global.gfx_preset == 3)
{
    // GRITTY 35MM: warm vintage cinema tungsten stock, softer bloom, heavier vignette
    ttr = min(1, ttr * 1.04);
    ttg *= 0.96;
    ttb *= 0.86;
    tlr += 0.008;
    tk += 0.06;
    tvig += 0.12;
    tb1 *= 0.82;
    tst *= 0.65;
}
// Smooth 1-second exponential ease
var te = 0.08;
g_tr = lerp(g_tr, ttr, te); g_tg = lerp(g_tg, ttg, te); g_tb = lerp(g_tb, ttb, te);
g_lr = lerp(g_lr, tlr, te); g_lg = lerp(g_lg, tlg, te); g_lb = lerp(g_lb, tlb, te);
g_k = lerp(g_k, tk, te);
g_vig = lerp(g_vig, tvig, te);
g_b1 = lerp(g_b1, tb1, te); g_b2 = lerp(g_b2, tb2, te);
g_br = lerp(g_br, tbr, te); g_bg = lerp(g_bg, tbg, te); g_bb = lerp(g_bb, tbb, te);
g_sr = lerp(g_sr, tsr, te); g_sg = lerp(g_sg, tsg, te); g_sb = lerp(g_sb, tsb, te);
g_st = lerp(g_st, tst, te);
g_desat = lerp(g_desat, tdes, 0.12);
g_noir = lerp(g_noir, tnoir, 0.12);
post_spd = lerp(post_spd, clamp(global.gfx_kick * 0.55, 0, 0.6), 0.25);
if ((current_time mod 70) < 18)
    post_seed++;
