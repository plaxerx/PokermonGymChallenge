-- Hidden Power: single-use League vouchers, one per type, each strengthening one card mechanic for the run.

POKE_HP_TYPES = { 'normal', 'fire', 'water', 'electric', 'grass', 'ice', 'fighting', 'poison', 'ground',
                  'flying', 'psychic', 'bug', 'rock', 'ghost', 'dragon', 'dark', 'steel', 'fairy', 'bird' }

POKE_HP_FOIL_XCHIPS = 1.5
POKE_HP_STONE_XCHIPS = 1.5
POKE_HP_PLANET_MULT = 1.5
POKE_HP_DARK_ODDS = 30

--- Whether this run has redeemed the given Hidden Power.
poke_hp = function(t)
  return G.GAME and G.GAME.poke_hp and G.GAME.poke_hp[t] or false
end

-- ------------------------------------------------------------ value changes

--- Values a power rewrites: the centre's config (for new cards) and the field each existing card copied from it.
local VALUES = {
  fire     = { { center = 'm_mult', config = 'mult', field = 'mult', to = 10 } },
  water    = { { center = 'm_bonus', config = 'bonus', field = 'bonus', to = 100, add = true } },
  electric = { { center = 'm_gold', config = 'h_dollars', field = 'h_dollars', to = 7 } },
  ice      = { { center = 'm_glass', config = 'Xmult', field = 'x_mult', to = 3 },
               { center = 'm_glass', config = 'extra', field = 'extra', to = 6 } },
  steel    = { { center = 'm_steel', config = 'h_x_mult', field = 'h_x_mult', to = 2 } },
  rock     = { { center = 'm_stone', config = 'bonus', field = 'bonus', to = 0, add = true },
               { center = 'm_stone', config = 'x_chips', field = 'x_chips', to = POKE_HP_STONE_XCHIPS, base = 1 } },
  grass    = { { center = 'm_poke_seed', config = 'extra.money', field = 'extra.money', to = 25 },
               { center = 'm_poke_flower', config = 'Xmult_flower', field = 'Xmult_flower', to = 3 } },
  bug      = { { center = 'e_holo', config = 'mult', edition = 'mult', to = 50 } },
  psychic  = { { center = 'e_polychrome', config = 'x_mult', edition = 'x_mult', to = 2 } },
  fighting = { { center = 'c_familiar', config = 'extra', field = 'extra', by = 1 },
               { center = 'c_grim', config = 'extra', field = 'extra', by = 1 },
               { center = 'c_incantation', config = 'extra', field = 'extra', by = 1 },
               { center = 'c_cryptid', config = 'extra', field = 'extra', by = 1 },
               { center = 'c_immolate', config = 'extra.dollars', field = 'extra.dollars', to = 40 },
               { center = 'c_talisman', config = 'max_highlighted', by = 1 },
               { center = 'c_deja_vu', config = 'max_highlighted', by = 1 },
               { center = 'c_trance', config = 'max_highlighted', by = 1 },
               { center = 'c_medium', config = 'max_highlighted', by = 1 } },
}

local function get_path(t, path)
  for part in path:gmatch('[^.]+') do
    if type(t) ~= 'table' then return nil end
    t = t[part]
  end
  return t
end

local function set_path(t, path, value)
  local parts = {}
  for part in path:gmatch('[^.]+') do parts[#parts + 1] = part end
  for i = 1, #parts - 1 do
    if type(t[parts[i]]) ~= 'table' then return end
    t = t[parts[i]]
  end
  t[parts[#parts]] = value
end

--- Every centre value as the game shipped it, read once before any power changes it.
local BASE = {}
local function base_of(center, path, fallback)
  local id = center .. '|' .. path
  if BASE[id] == nil then
    local c = G.P_CENTERS[center]
    local v = c and c.config and get_path(c.config, path)
    BASE[id] = v == nil and (fallback or false) or v
  end
  return BASE[id] or nil
end

local function target_of(rule)
  local base = base_of(rule.center, rule.config, rule.base)
  if rule.by then return base and base + rule.by end
  return rule.to
end

--- Ghost: every Tarot that selects cards selects one more, and every Tarot that creates cards (The Emperor's
--- tarots, The High Priestess's planets) creates one more.
local function tarot_rules()
  local rules = {}
  for _, c in ipairs(G.P_CENTER_POOLS.Tarot or {}) do
    for _, field in ipairs({ 'max_highlighted', 'tarots', 'planets' }) do
      if type(c.config) == 'table' and type(c.config[field]) == 'number' then
        rules[#rules + 1] = { center = c.key, config = field, by = 1 }
      end
    end
  end
  -- The two money Tarots pay out to a higher cap.
  rules[#rules + 1] = { center = 'c_hermit', config = 'extra', to = 40 }
  rules[#rules + 1] = { center = 'c_temperance', config = 'extra', to = 100 }
  return rules
end

local function rules_for(t)
  if t == 'ghost' then return tarot_rules() end
  return VALUES[t] or {}
end

--- Points every changed centre at the run's powers; runs at run start and on redeem.
local function sync_centers()
  for _, t in ipairs(POKE_HP_TYPES) do
    for _, rule in ipairs(rules_for(t)) do
      local c = G.P_CENTERS[rule.center]
      if c and c.config then
        local base = base_of(rule.center, rule.config, rule.base)
        local want = poke_hp(t) and target_of(rule) or base
        if want ~= nil then set_path(c.config, rule.config, want) end
      end
    end
  end
  -- Vanilla Stone carries SMODS's generate_ui = 0 sentinel, which skips loc_vars; Rock needs SMODS's own UI to show X Chips.
  local stone = G.P_CENTERS.m_stone
  if stone and SMODS.Enhancement then
    stone.generate_ui = poke_hp('rock') and SMODS.Enhancement.generate_ui or 0
  end
  if poke_hp_text_sync then poke_hp_text_sync() end
end

local function all_cards()
  local cards, seen = {}, {}
  local function add(card)
    if card and not seen[card] then seen[card] = true; cards[#cards + 1] = card end
  end
  for _, card in ipairs(G.playing_cards or {}) do add(card) end
  -- Any of these can be nil (no shop, no open pack), so they are walked by name, not with ipairs.
  for _, name in ipairs({ 'jokers', 'consumeables', 'shop_jokers', 'pack_cards', 'hand', 'deck' }) do
    local area = G[name]
    for _, card in ipairs(area and area.cards or {}) do add(card) end
  end
  return cards
end

--- Every copy of a rule's value a card carries. set_ability copies each config key into ability under its own
--- name (Glass keeps both Xmult and x_mult), and a consumable's ability.consumeable stops being the centre's
--- own config once the run is saved and reloaded.
local function value_slots(card, rule)
  local slots, seen = {}, {}
  local function add(tbl, path)
    if type(tbl) == 'table' and not seen[tostring(tbl) .. path] then
      seen[tostring(tbl) .. path] = true
      slots[#slots + 1] = { tbl, path }
    end
  end
  add(card.ability, rule.field or rule.config)
  if get_path(card.ability, rule.config) ~= nil then add(card.ability, rule.config) end
  local own = card.ability.consumeable
  if own and own ~= card.config.center.config then add(own, rule.config) end
  return slots
end

--- Brings the cards already in the run up to a power. A repair pass at run start skips additive rules, which
--- cannot tell an upgraded card from a fresh one; matching rules only touch values still at the shipped base.
local function migrate_cards(t, repair)
  for _, rule in ipairs(rules_for(t)) do
    local base, want = base_of(rule.center, rule.config, rule.base), target_of(rule)
    if base ~= nil and want ~= nil and not (repair and rule.add) then
      for _, card in ipairs(all_cards()) do
        if rule.edition then
          local kind = rule.center:gsub('^e_', '')
          if card.edition and card.edition[kind] and card.edition[rule.edition] == base then
            card.edition[rule.edition] = want
          end
        elseif card.config and card.config.center and card.config.center.key == rule.center and card.ability then
          for _, slot in ipairs(value_slots(card, rule)) do
            local have = get_path(slot[1], slot[2])
            if rule.add and type(have) == 'number' then
              set_path(slot[1], slot[2], have + (want - base))
            elseif have == base or (have == nil and rule.base ~= nil) then
              set_path(slot[1], slot[2], want)
            end
          end
        end
      end
    end
  end
end

-- --------------------------------------------------------- one-time hooks

local installed = false

--- Wraps centre methods once SMODS has finished building them.
local function install_center_hooks()
  if installed then return end
  installed = true

  -- Dragon: each Shiny card gives two Booster Pack slots, not one.
  local shiny = G.P_CENTERS.e_poke_shiny
  if shiny then
    local shiny_locv = shiny.loc_vars
    shiny.loc_vars = function(self, info_queue, card)
      if poke_hp('dragon') then return { key = 'e_poke_shiny_pgc_hp', vars = {} } end
      return shiny_locv and shiny_locv(self, info_queue, card) or {}
    end
  end

  local foil = G.P_CENTERS.e_foil
  if foil then
    local calc, locv = foil.calculate, foil.loc_vars
    foil.calculate = function(self, card, context)
      if poke_hp('flying') and (context.pre_joker or (context.main_scoring and context.cardarea == G.play)) then
        return { xchips = POKE_HP_FOIL_XCHIPS }
      end
      return calc and calc(self, card, context)
    end
    foil.loc_vars = function(self, info_queue, card)
      if poke_hp('flying') then return { key = 'e_foil_pgc_hp', vars = { POKE_HP_FOIL_XCHIPS } } end
      return locv and locv(self, info_queue, card) or {}
    end
  end

  local stone = G.P_CENTERS.m_stone
  if stone then
    local locv = stone.loc_vars
    stone.loc_vars = function(self, info_queue, card)
      if poke_hp('rock') then return { key = 'm_stone_pgc_hp', vars = { POKE_HP_STONE_XCHIPS } } end
      return locv and locv(self, info_queue, card) or {}
    end
  end
end

--- Run start: point centres at the run's powers and recount Dragon's packs.
poke_hp_sync = function()
  install_center_hooks()
  sync_centers()
  -- Cards saved before a power was redeemed, or before this repair existed, are brought up to it.
  for _, t in ipairs(POKE_HP_TYPES) do
    if poke_hp(t) then migrate_cards(t, true) end
  end
  if poke_hp_dragon_sync then poke_hp_dragon_sync() end
  if poke_hp('fairy') then poke_hp_fairy_refresh() end
end

--- Redeeming a Hidden Power.
poke_hp_redeem = function(t)
  G.GAME.poke_hp = G.GAME.poke_hp or {}
  if G.GAME.poke_hp[t] then return end
  install_center_hooks()
  migrate_cards(t)
  G.GAME.poke_hp[t] = true
  sync_centers()
  if t == 'bird' then
    poke_hp_glitch_all()
    poke_hp_glitch()
  end
  if t == 'dragon' and poke_hp_dragon_sync then poke_hp_dragon_sync() end
  if t == 'fairy' then poke_hp_fairy_refresh() end
end

-- ------------------------------------------------------------ probabilities

--- Normal, Poison and Ghost: denominators scaled so the base odds become the new ones.
local ODDS = {
  lucky_mult = { 'normal', 3 / 5 },
  lucky_money = { 'normal', 6 / 15 },
  hazard = { 'poison', 8 / 3 },
  wheel_of_fortune = { 'ghost', 3 / 4 },
}

poke_hp_calculate = function(context)
  -- Bird: every played or discarded hand rerolls the glitch.
  if (context.press_play or context.pre_discard) and poke_hp('bird') then poke_hp_glitch() end

  if context.mod_probability and context.identifier and ODDS[context.identifier] then
    local rule = ODDS[context.identifier]
    if poke_hp(rule[1]) and context.denominator then
      return { denominator = context.denominator * rule[2] }
    end
  end

  -- Dark: shop playing cards can roll Negative.
  if context.modify_shop_card and poke_hp('dark') and context.card then
    local card = context.card
    local set = card.ability and card.ability.set
    if (set == 'Default' or set == 'Enhanced') and not card.edition
        and SMODS.pseudorandom_probability(card, 'pgc_hp_dark', 1, POKE_HP_DARK_ODDS, 'pgc_hp_dark') then
      card:set_edition({ negative = true }, true)
    end
  end
end

-- ------------------------------------------------------------ Ground

local level_up_hand_ref = level_up_hand
function level_up_hand(card, hand, instant, amount, statustext)
  -- Black Hole is a Spectral but levels hands like a Planet, so Ground boosts it too.
  local planetary = card and card.ability and (card.ability.set == 'Planet' or card.ability.name == 'Black Hole')
  if not (poke_hp('ground') and planetary) then
    return level_up_hand_ref(card, hand, instant, amount, statustext)
  end
  amount = amount or 1
  SMODS.upgrade_poker_hands({
    hands = hand,
    func = function(base, h, parameter, level_up)
      return base + G.GAME.hands[h]['l_' .. parameter] * level_up * POKE_HP_PLANET_MULT
    end,
    level_up = amount,
    from = card,
    instant = instant,
    StatusText = statustext,
  })
end

-- Planet text reads l_mult/l_chips from G.GAME.hands as it is built, so they are shown boosted for that call only.
local generate_card_ui_ref = generate_card_ui
function generate_card_ui(_c, ...)
  local hand = poke_hp('ground') and _c and _c.set == 'Planet' and _c.config and _c.config.hand_type
  local h = hand and G.GAME.hands and G.GAME.hands[hand]
  if not (h and h.l_mult and h.l_chips) then return generate_card_ui_ref(_c, ...) end
  local l_mult, l_chips = h.l_mult, h.l_chips
  h.l_mult, h.l_chips = l_mult * POKE_HP_PLANET_MULT, l_chips * POKE_HP_PLANET_MULT
  local ok, ret = pcall(generate_card_ui_ref, _c, ...)
  h.l_mult, h.l_chips = l_mult, l_chips
  if not ok then error(ret, 0) end
  return ret
end

-- ------------------------------------------------------------ Fighting

local SEAL_SPECTRALS = { Talisman = true, ['Deja Vu'] = true, Trance = true, Medium = true }

local can_use_ref = Card.can_use_consumeable
function Card:can_use_consumeable(any_state, skip_check)
  if poke_hp('fighting') and self.ability and self.ability.name == 'Aura' and G.hand then
    local n = #G.hand.highlighted
    if n < 1 or n > 2 then return false end
    for _, card in ipairs(G.hand.highlighted) do
      if card.edition then return false end
    end
    return true
  end
  -- Ankh keeps every Joker under Fighting, so its copy needs a free slot.
  if poke_hp('fighting') and self.ability and self.ability.name == 'Ankh' and G.jokers then
    return #G.jokers.cards > 0 and #G.jokers.cards < G.jokers.config.card_limit
  end
  return can_use_ref(self, any_state, skip_check)
end

-- Ankh and Hex destroy only Jokers SMODS.is_eternal rejects, so Fighting marks every Joker eternal to them.
local is_eternal_ref = SMODS.is_eternal
function SMODS.is_eternal(card, trigger)
  local name = type(trigger) == 'table' and trigger.ability and trigger.ability.name
  if (name == 'Ankh' or name == 'Hex') and poke_hp('fighting') and card and card.area == G.jokers then return true end
  return is_eternal_ref(card, trigger)
end

local use_ref = Card.use_consumeable
function Card:use_consumeable(area, copier)
  local name = self.ability and self.ability.name
  local extra_cards = {}
  if poke_hp('fighting') and G.hand and (SEAL_SPECTRALS[name] or name == 'Aura') then
    for i = 2, #G.hand.highlighted do extra_cards[#extra_cards + 1] = G.hand.highlighted[i] end
  end
  local seal = self.ability and self.ability.extra
  -- Fighting: Wraith keeps your money; the flag spares the one reset its own event makes.
  local spare = poke_hp('fighting') and name == 'Wraith'
  if spare then G.GAME.pgc_wraith_spare = true end
  local ret = use_ref(self, area, copier)
  if spare then
    G.E_MANAGER:add_event(Event({ func = function() G.GAME.pgc_wraith_spare = nil return true end }))
  end

  -- Ghost: The Fool creates a second copy of the last Tarot or Planet, if there is room.
  if poke_hp('ghost') and name == 'The Fool' and G.GAME.last_tarot_planet then
    local last = G.GAME.last_tarot_planet
    G.E_MANAGER:add_event(Event({ trigger = 'after', delay = 0.4, func = function()
      if #G.consumeables.cards < G.consumeables.config.card_limit then
        local card = create_card('Tarot_Planet', G.consumeables, nil, nil, nil, nil, last, 'fool')
        card:add_to_deck()
        G.consumeables:emplace(card)
      end
      return true
    end }))
  end

  if #extra_cards > 0 then
    G.E_MANAGER:add_event(Event({ trigger = 'after', delay = 0.1, func = function()
      for _, card in ipairs(extra_cards) do
        if name == 'Aura' then
          card:set_edition(poll_edition('aura', nil, true, true), true)
        else
          card:set_seal(seal, nil, true)
        end
      end
      return true
    end }))
  end

  -- Ectoplasm and Ouija: their hand size cost is one smaller.
  if poke_hp('fighting') and (name == 'Ectoplasm' or name == 'Ouija') then
    G.E_MANAGER:add_event(Event({ func = function()
      G.hand:change_size(1)
      return true
    end }))
  end
  return ret
end

-- Ghost: Judgement's Joker rolls its rarity on these odds instead of vanilla's 70/25/5.
POKE_HP_JUDGEMENT_ODDS = { { 1, 0.40 }, { 2, 0.35 }, { 3, 0.25 } }

-- create_card seeds Judgement's rarity roll 'rarity'..ante..'jud', the only roll that key ends.
local poll_rarity_ref = SMODS.poll_rarity
SMODS.poll_rarity = function(pool_key, rand_key)
  if pool_key == 'Joker' and type(rand_key) == 'string' and rand_key:sub(-3) == 'jud' and poke_hp('ghost') then
    local roll, acc = pseudorandom(pseudoseed(rand_key)), 0
    for _, odds in ipairs(POKE_HP_JUDGEMENT_ODDS) do
      acc = acc + odds[2]
      if roll < acc then
        -- A rarity with nothing left to give falls back to the ordinary roll.
        local pool = get_current_pool('Joker', odds[1], false, nil)
        if not (#pool == 1 and pool[1] == 'empty_rarity') then return odds[1] end
        break
      end
    end
  end
  return poll_rarity_ref(pool_key, rand_key)
end

local ease_dollars_ref = ease_dollars
function ease_dollars(mod, instant)
  if G.GAME and G.GAME.pgc_wraith_spare then
    local ok, losing = pcall(function() return mod < 0 end)
    if ok and losing then
      G.GAME.pgc_wraith_spare = nil
      return
    end
  end
  return ease_dollars_ref(mod, instant)
end

-- Vanilla text for these is fixed ("1 selected", "-1 hand size") or reads ecto_minus directly, so Fighting swaps in its own.
local FIGHTING_CARDS = { 'c_talisman', 'c_deja_vu', 'c_trance', 'c_medium', 'c_aura', 'c_ouija', 'c_ectoplasm', 'c_ankh', 'c_hex',
                         'c_wraith' }
local FIGHTING_INFO = { c_aura = { 'e_foil', 'e_holo', 'e_polychrome' }, c_ectoplasm = { 'e_negative' }, c_hex = { 'e_polychrome' } }
local FIGHTING_SEALS = { c_talisman = 'gold_seal', c_deja_vu = 'red_seal', c_trance = 'blue_seal', c_medium = 'purple_seal' }
local fighting_base = {}

-- The seal tooltip, found the way vanilla does for Talisman and its siblings.
local function seal_center(badge)
  return G.P_SEALS[badge] or G.P_SEALS[(SMODS.Seal and SMODS.Seal.badge_to_key and SMODS.Seal.badge_to_key[badge]) or '']
end

-- SMODS's Center UI calls loc_vars; vanilla centres have no fake-card method, so a placeholder card stands in.
local function fighting_generate_ui(self, info_queue, card, desc_nodes, specific_vars, full_UI_table)
  return SMODS.Center.generate_ui(self, info_queue, card or {}, desc_nodes, specific_vars, full_UI_table)
end

local function fighting_loc_vars(self, info_queue)
  for _, k in ipairs(FIGHTING_INFO[self.key] or {}) do info_queue[#info_queue + 1] = G.P_CENTERS[k] end
  if FIGHTING_SEALS[self.key] then info_queue[#info_queue + 1] = seal_center(FIGHTING_SEALS[self.key]) end
  if self.key == 'c_ankh' then
    -- Vanilla's note that the copy loses Negative, shown when a Negative Joker is held.
    for _, v in ipairs((G.jokers and G.jokers.cards) or {}) do
      if v.edition and v.edition.negative and G.localization.descriptions.Other.remove_negative then
        info_queue[#info_queue + 1] = G.P_CENTERS.e_negative
        local main_end = {}
        localize({ type = 'other', key = 'remove_negative', nodes = main_end, vars = {} })
        return { key = 'c_ankh_pgc_hp', main_end = main_end[1] }
      end
    end
  end
  if self.key == 'c_ectoplasm' then
    local cost = math.max(((G.GAME and G.GAME.ecto_minus) or 1) - 1, 0)
    return { key = cost > 0 and 'c_ectoplasm_pgc_hp' or 'c_ectoplasm_pgc_hp_free', vars = { cost } }
  end
  return { key = self.key .. '_pgc_hp' }
end

-- Fairy's Wild card and Flower Pot changes, which vanilla's fixed text never mentions.
local function enhancement_generate_ui(self, ...)
  return SMODS.Enhancement.generate_ui(self, ...)
end

local TEXT_SWAPS = {
  m_wild = { power = 'fairy', ui = enhancement_generate_ui,
             loc_vars = function() return { key = 'm_wild_pgc_hp' } end },
  j_flower_pot = { power = 'fairy', ui = fighting_generate_ui,
                   loc_vars = function(self, info_queue, card)
                     local cfg = (card and card.ability) or self.config
                     return { key = 'j_flower_pot_pgc_hp', vars = { cfg.extra } }
                   end },
  c_judgement = { power = 'ghost', ui = fighting_generate_ui,
                  loc_vars = function() return { key = 'c_judgement_pgc_hp' } end },
  -- Vanilla's Fool shows the card it would make under its text; this keeps that line.
  c_fool = { power = 'ghost', ui = fighting_generate_ui,
             loc_vars = function(self, info_queue, card)
               local fool_c = G.GAME.last_tarot_planet and G.P_CENTERS[G.GAME.last_tarot_planet] or nil
               local last = fool_c and localize({ type = 'name_text', key = fool_c.key, set = fool_c.set }) or localize('k_none')
               local colour = (not fool_c or fool_c.name == 'The Fool') and G.C.RED or G.C.GREEN
               if fool_c and fool_c.name ~= 'The Fool' then info_queue[#info_queue + 1] = fool_c end
               return { key = 'c_fool_pgc_hp', main_end = {
                 { n = G.UIT.C, config = { align = 'bm', padding = 0.02 }, nodes = {
                   { n = G.UIT.C, config = { align = 'm', colour = colour, r = 0.05, padding = 0.05 }, nodes = {
                     { n = G.UIT.T, config = { text = ' ' .. last .. ' ', colour = G.C.UI.TEXT_LIGHT, scale = 0.3, shadow = true } },
                   } },
                 } },
               } }
             end },
}
for _, key in ipairs(FIGHTING_CARDS) do
  TEXT_SWAPS[key] = { power = 'fighting', ui = fighting_generate_ui, loc_vars = fighting_loc_vars }
end

--- Points each swapped description at its power's text while that power is redeemed, and back to vanilla otherwise.
poke_hp_text_sync = function()
  if not (SMODS.Center and SMODS.Center.generate_ui and SMODS.Enhancement) then return end
  for key, swap in pairs(TEXT_SWAPS) do
    local c = G.P_CENTERS[key]
    if c then
      fighting_base[key] = fighting_base[key] or { ui = c.generate_ui or false, lv = c.loc_vars or false }
      if poke_hp(swap.power) then
        c.generate_ui, c.loc_vars = swap.ui, swap.loc_vars
      else
        c.generate_ui, c.loc_vars = fighting_base[key].ui or nil, fighting_base[key].lv or nil
      end
    end
  end
end

-- ------------------------------------------------------------ Dragon

local function is_shiny(card)
  return card and card.edition and card.edition.poke_shiny and card.added_to_deck
end

--- Each owned Shiny card adds one more Booster Pack slot on top of the one it already gives.
poke_hp_dragon_sync = function()
  if not (G.GAME and G.jokers) then return end
  local want = 0
  if poke_hp('dragon') then
    for _, card in ipairs(all_cards()) do
      if is_shiny(card) then want = want + 1 end
    end
  end
  local have = G.GAME.poke_hp_dragon_packs or 0
  if want ~= have then
    G.GAME.poke_hp_dragon_packs = want
    SMODS.change_booster_limit(want - have)
  end
end

local function dragon_after(fn)
  return function(self, ...)
    local ret = fn(self, ...)
    if poke_hp('dragon') then poke_hp_dragon_sync() end
    return ret
  end
end

Card.add_to_deck = dragon_after(Card.add_to_deck)
Card.remove_from_deck = dragon_after(Card.remove_from_deck)
Card.set_edition = dragon_after(Card.set_edition)

-- ------------------------------------------------------------ Dark

--- Negative playing cards can't be duplicated as Negative.
local copy_card_ref = copy_card
function copy_card(other, new_card, card_scale, playing_card, strip_edition)
  local card = copy_card_ref(other, new_card, card_scale, playing_card, strip_edition)
  if poke_hp('dark') and card and card.edition and card.edition.negative and other
      and (other.playing_card or playing_card) then
    card:set_edition(nil, true)
  end
  return card
end

-- ------------------------------------------------------------ Fairy

local function is_wild(card)
  return card and card.playing_card and SMODS.has_any_suit(card)
end

-- SMODS's set_debuff lets a mod hook veto every debuff source with 'prevent_debuff'; hooks.lua calls this from there.
poke_hp_fairy_immune = function(card)
  return poke_hp('fairy') and is_wild(card) or false
end

--- Clears debuffs Wild cards already carry, e.g. from a save made before the fix.
poke_hp_fairy_refresh = function()
  if not SMODS.recalc_debuff then return end
  for _, card in ipairs(all_cards()) do
    if card.debuff and is_wild(card) then SMODS.recalc_debuff(card) end
  end
end

if pokermon and pokermon.suit_check then
  local suit_check_ref = pokermon.suit_check
  pokermon.suit_check = function(hand, num)
    if poke_hp('fairy') then
      for _, card in pairs(hand or {}) do
        if is_wild(card) and not card.debuff then return true end
      end
    end
    return suit_check_ref(hand, num)
  end
end

--- Flower Pot: one scoring Wild card covers all four suits.
local calculate_joker_ref = Card.calculate_joker
function Card:calculate_joker(context)
  local ret = calculate_joker_ref(self, context)
  if ret or not (context.joker_main and poke_hp('fairy') and self.ability and self.ability.name == 'Flower Pot')
      or self.debuff then
    return ret
  end
  for _, card in ipairs(context.scoring_hand or {}) do
    if is_wild(card) and not card.debuff then
      return { message = localize{ type = 'variable', key = 'a_xmult', vars = { self.ability.extra } },
               Xmult_mod = self.ability.extra }
    end
  end
  return ret
end

-- ------------------------------------------------------------ Bird

POKE_HP_GLITCH_MIN, POKE_HP_GLITCH_MAX = 0.1, 10

--- Counters and limits the glitch leaves alone: scrambling them would corrupt the card rather than its values.
local GLITCH_SKIP = { 'energy', 'evo', 'round', 'form', 'level', 'limit', 'count', 'slot', 'tally',
                      'order', 'id', 'index', 'turn', 'played', 'cost', 'value', 'stage', 'sort' }

local function glitchable(key)
  key = tostring(key):lower()
  for _, part in ipairs(GLITCH_SKIP) do
    if key:find(part, 1, true) then return false end
  end
  return true
end

--- Every number on a card the glitch may touch, as {table, key, path}.
local function glitch_targets(card)
  local out = {}
  local function walk(t, prefix, depth)
    for k, v in pairs(t) do
      if type(k) == 'string' and glitchable(k) then
        if type(v) == 'number' then
          out[#out + 1] = { t, k, prefix .. k }
        elseif type(v) == 'table' and depth < 2 and not getmetatable(v) then
          walk(v, prefix .. k .. '.', depth + 1)
        end
      end
    end
  end
  local a = card.ability or {}
  for _, k in ipairs({ 'mult', 'h_mult', 'h_x_mult', 'h_dollars', 'p_dollars', 't_mult', 't_chips', 'x_mult',
                       'h_chips', 'x_chips', 'h_x_chips', 'bonus', 'perma_bonus', 'perma_mult' }) do
    if type(a[k]) == 'number' then out[#out + 1] = { a, k, k } end
  end
  if type(a.extra) == 'number' then
    out[#out + 1] = { a, 'extra', 'extra' }
  elseif type(a.extra) == 'table' then
    walk(a.extra, 'extra.', 0)
  end
  if card.edition then
    for _, k in ipairs({ 'chips', 'mult', 'x_mult' }) do
      if type(card.edition[k]) == 'number' then out[#out + 1] = { card.edition, k, 'edition.' .. k } end
    end
  end
  return out
end

local function tidy(v)
  if math.abs(v) >= 10 then return math.floor(v + 0.5) end
  return math.floor(v * 100 + 0.5) / 100
end

--- Log-uniform between the bounds, so X0.1 and X10 are equally likely.
local function glitch_factor()
  local lo, hi = math.log(POKE_HP_GLITCH_MIN), math.log(POKE_HP_GLITCH_MAX)
  return math.exp(lo + (hi - lo) * pseudorandom('pgc_hp_glitch'))
end

local function is_glitched(card)
  return card and card.edition and card.edition.pgc_glitched and true or false
end

--- Rerolls every Glitched card's values, and restores cards that lost the edition.
poke_hp_glitch = function()
  for _, card in ipairs(all_cards()) do
    local state = card.ability and card.ability.pgc_glitch
    local glitched = is_glitched(card)
    if glitched or state then
      state = state or {}
      local fresh = {}
      for _, target in ipairs(glitch_targets(card)) do
        local t, k, path = target[1], target[2], target[3]
        local old = state[path]
        if not old or old == 0 then old = 1 end
        local true_value = t[k] / old
        -- Neutral values (0 and X1) stay neutral; a glitch scrambles what a card does, not what it lacks.
        if glitched and true_value ~= 0 and true_value ~= 1 then
          local v = true_value * glitch_factor()
          -- Rounding never lands on 0, or the next reroll could not recover the true value.
          t[k] = tidy(v) ~= 0 and tidy(v) or v
          fresh[path] = t[k] / true_value
        else
          t[k] = tidy(true_value)
        end
      end
      card.ability.pgc_glitch = glitched and fresh or nil
    end
  end
end

-- The Glitched edition: no bonus of its own, only the scrambling above. Never offered on its own.
SMODS.Shader({ key = 'glitched', path = 'glitched.fs' })
SMODS.Edition({
  key = 'glitched',
  shader = 'glitched',
  config = {},
  in_shop = false,
  weight = 0,
  extra_cost = 0,
  discovered = true,
  unlocked = true,
  sound = { sound = 'foil1', per = 0.55, vol = 0.5 },
  get_weight = function(self) return 0 end,
  in_pool = function(self) return false end,
  loc_txt = {
    name = 'Glitched',
    label = 'Glitched',
    text = { 'All values on this card are', 'scrambled between {X:mult,C:white} X0.1 {} and {X:mult,C:white} X10 {}',
             '{C:inactive}(Rerolls every hand played or discarded)' },
  },
})

--- Once Bird is redeemed, every edition a card gains becomes Glitched instead.
local function wants_edition(edition)
  if edition == nil then return false end
  if type(edition) == 'table' then return next(edition) ~= nil end
  return edition ~= '' and edition ~= 'e_base'
end

local function already_glitched(edition)
  return edition == 'e_pgc_glitched' or (type(edition) == 'table' and (edition.pgc_glitched or edition.key == 'e_pgc_glitched'))
end

local set_edition_ref = Card.set_edition
function Card:set_edition(edition, immediate, silent, delay)
  if poke_hp('bird') and wants_edition(edition) and not already_glitched(edition) then
    edition = 'e_pgc_glitched'
  end
  return set_edition_ref(self, edition, immediate, silent, delay)
end

--- Redeeming Bird: every edition already in the run turns Glitched.
poke_hp_glitch_all = function()
  for _, card in ipairs(all_cards()) do
    if card.edition and next(card.edition) ~= nil and not is_glitched(card) then
      card:set_edition('e_pgc_glitched', true, true)
    end
  end
end

--- Draws the Glitched shader over a card; the Bird voucher uses it so the ticket glitches too.
poke_hp_draw_glitch = function(card)
  if card and card.children and card.children.center and G.SHADERS and G.SHADERS.pgc_glitched then
    card.children.center:draw_shader('pgc_glitched', nil, card.ARGS.send_to_shader)
  end
end

