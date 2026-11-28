-- Only the strings this mod owns; Pokermon supplies everything else.
return {
    descriptions = {
        Stake = {
            stake_pgc_pokeball = {
            name = "Poke Ball Stake",
            text = {
            "Custom stakes, antes, and boss blinds.",
            "Collect {C:attention}8{} Gym Badges then battle",
            "the {C:attention}Elite Four{} and {C:attention}Champion",
            "Start with {C:attention}6{} Joker slots",
            },
            },
            stake_pgc_greatball = {
            name = "Great Ball Stake",
            text = {
            "Jokers in the shop cost {C:money}$1{} more",
            "Stronger Blind sizes",
            "{s:0.8}Applies all previous {s:0.8,C:attention}Ball{s:0.8} Stakes"
            },
            },
            stake_pgc_ultraball = {
            name = "Ultra Ball Stake",
            text = {
            "{C:blue}-1{} Hand",
            "Stronger ante scaling",
            "{s:0.8}Applies all previous {s:0.8,C:attention}Ball{s:0.8} Stakes"
            },
            },
            stake_pgc_masterball = {
            name = "Master Ball Stake",
            text = {
            "{C:attention}-1{} hand size",
            "{C:dark_edition}Negative{} Jokers retooled",
            "New Game+ challenges carry over",
            "{s:0.8}Applies all previous {s:0.8,C:attention}Ball{s:0.8} Stakes"
            },
            },
        },
        -- Hidden Power Flying, Rock, Fairy and Dragon rewrite what Foil, Stone, Wild, Flower Pot and Shiny do.
        Edition = {
            e_foil_pgc_hp = {
                name = "Foil",
                text = { "{X:chips,C:white} X#1# {} Chips" },
            },
            e_poke_shiny_pgc_hp = {
                name = "Shiny",
                text = { "{C:attention}+2{} Booster Packs in shop" },
            },
        },
        Enhanced = {
            m_stone_pgc_hp = {
                name = "Stone Card",
                text = { "{X:chips,C:white} X#1# {} Chips", "no rank or suit" },
            },
            m_wild_pgc_hp = {
                name = "Wild Card",
                text = { "Can be used", "as any suit", "{C:attention}Can't{} be debuffed" },
            },
        },
        Joker = {
            j_flower_pot_pgc_hp = {
                name = "Flower Pot",
                text = {
                    "{X:mult,C:white} X#1# {} Mult if poker",
                    "hand contains a",
                    "{C:diamonds}Diamond{} card, {C:clubs}Club{} card,",
                    "{C:hearts}Heart{} card, and {C:spades}Spade{} card",
                    "{C:inactive}(A scoring {C:attention}Wild{C:inactive} card counts as all four)",
                },
            },
        },
        -- Hidden Power Fighting: seal spectrals and Aura take 2 cards, Ectoplasm and Ouija cost 1 less hand size.
        Spectral = {
            c_talisman_pgc_hp = { name = "Talisman", text = { "Add a {C:attention}Gold Seal{}", "to up to {C:attention}2{} selected", "cards in your hand" } },
            c_deja_vu_pgc_hp = { name = "Deja Vu", text = { "Add a {C:red}Red Seal{}", "to up to {C:attention}2{} selected", "cards in your hand" } },
            c_trance_pgc_hp = { name = "Trance", text = { "Add a {C:blue}Blue Seal{}", "to up to {C:attention}2{} selected", "cards in your hand" } },
            c_medium_pgc_hp = { name = "Medium", text = { "Add a {C:purple}Purple Seal{}", "to up to {C:attention}2{} selected", "cards in your hand" } },
            c_aura_pgc_hp = { name = "Aura", text = { "Add {C:dark_edition}Foil{}, {C:dark_edition}Holographic{},", "or {C:dark_edition}Polychrome{} effect to", "up to {C:attention}2{} selected cards in hand" } },
            c_ouija_pgc_hp = { name = "Ouija", text = { "Converts all cards", "in hand to a single", "random {C:attention}rank" } },
            c_ectoplasm_pgc_hp = { name = "Ectoplasm", text = { "Add {C:dark_edition}Negative{} to", "a random {C:attention}Joker,", "{C:red}-#1#{} hand size" } },
            c_ectoplasm_pgc_hp_free = { name = "Ectoplasm", text = { "Add {C:dark_edition}Negative{} to", "a random {C:attention}Joker" } },
            c_ankh_pgc_hp = { name = "Ankh", text = { "Create a copy of a", "random {C:attention}Joker{}" } },
            c_hex_pgc_hp = { name = "Hex", text = { "Add {C:dark_edition}Polychrome{} to a", "random {C:attention}Joker{}" } },
            c_wraith_pgc_hp = { name = "Wraith", text = { "Creates a random", "{C:red}Rare{C:attention} Joker{}" } },
        },
        -- Hidden Power Ghost: The Fool makes two, Judgement rolls better rarities.
        Tarot = {
            c_judgement_pgc_hp = { name = "Judgement", text = { "Creates a random", "{C:attention}Joker{} card", "{C:inactive}(Must have room)",
                                                               "{C:blue}40%{} Common, {C:green}35%{} Uncommon, {C:red}25%{} Rare" } },
            c_fool_pgc_hp = { name = "The Fool", text = { "Creates {C:attention}2{} copies of the last", "{C:tarot}Tarot{} or {C:planet}Planet{} card",
                                                         "used during this run", "{s:0.8,C:tarot}The Fool{s:0.8} excluded" } },
        },
        Other = {
            pgc_pokeball_sticker = {
            name = "Poke Ball Sticker",
            text = {
            "Used this {C:attention}Joker{}",
            "to beat the {C:attention}League{} on",
            "{C:attention}Poke Ball Stake{} difficulty",
            },
            },
            pgc_greatball_sticker = {
            name = "Great Ball Sticker",
            text = {
            "Used this {C:attention}Joker{}",
            "to beat the {C:attention}League{} on",
            "{C:attention}Great Ball Stake{} difficulty",
            },
            },
            pgc_ultraball_sticker = {
            name = "Ultra Ball Sticker",
            text = {
            "Used this {C:attention}Joker{}",
            "to beat the {C:attention}League{} on",
            "{C:attention}Ultra Ball Stake{} difficulty",
            },
            },
            pgc_masterball_sticker = {
            name = "Master Ball Sticker",
            text = {
            "Used this {C:attention}Joker{}",
            "to beat the {C:attention}League{} on",
            "{C:attention}Master Ball Stake{} difficulty",
            },
            },
        },
    },
    misc = {
        dictionary = {
            poke_hud_gen = "Gen",
            poke_hud_trainer = "Trainer",
            poke_gen_tip_1 = "A fresh region at {C:attention}10X{} Blind size",
            poke_gen_tip_region = "{C:attention}%s{} begins at {C:attention}10X{} Blind size",
            poke_gen_tip_money = "Money is capped at {C:money}$%d{}: you bank {C:money}$%d{}",
            poke_gen_tip_bans = "{C:red}%d{} hands banned, adding {C:red}%s{}",
            poke_gen_tip_bans_same = "{C:red}%d{} hands banned, none new",
            poke_gen_tip_2 = "Keep your {C:attention}selected{} Joker and consumable, or the leftmost",
            poke_gen_tip_2_daycare = "Keep {C:attention}%d{} selected Jokers {C:inactive}(Day Care){} and a consumable, or the leftmost",
            poke_gen_tip_2b = "{C:attention}Eternal{} Jokers are always kept",
            poke_gen_tip_3 = "Money is set to {C:money}$25{}",
            poke_gen_tip_4 = "Vouchers and hand levels are kept",
            poke_gen_tip_4b = "Deck resets to {C:attention}52{}: your last hand and held cards stay",
            poke_gen_tip_4c = "Your most played hand is {C:red}banned{}, one more per region",
            poke_gen_tip_4d = "A random {C:attention}Challenge{} takes hold for the region",
            poke_hand_banned = "Banned by the League",
            poke_banned_hands = "Banned Hands",
            poke_challenges_tab = "Challenges",
            poke_crowd_medium = "Medium Blind",
            pgc_master_mode = "Nuzlocke Mode",
            pgc_master_mode_toggle = "Enable Nuzlocke Mode",
            pgc_master_mode_info_1 = "Gym Leaders use 30 more statuses: 22 new, 8 from vanilla Boss Blinds",
            pgc_master_mode_info_2 = "No status repeats within a region",
            pgc_master_mode_info_3 = "Takes effect on new League runs",
            poke_gen_tip_5 = "Your whole team is credited with the {C:attention}stake{}",
            poke_gen_tip_6 = "{C:inactive}Applied at Cash Out{}",
            poke_gen_warn = "Cash Out ends this generation!",
            poke_cash_out_warn = "Cash Out (Region Ends)",
            poke_choose_1 = "Upcoming",
            poke_choose_2 = "Trainers",
        },
    },
}
