-- Recoloured Blanks: repeatable, and only offered once every other voucher is bought.

local function league_voucher(index, def)
  def.atlas = 'AtlasLeagueVouchers'
  def.pos = { x = index, y = 0 }
  def.cost = 10
  def.discovered = true
  def.unlocked = true
  def.poke_league_voucher = true
  -- Offered by the League's own picker, never by the ordinary pool.
  def.in_pool = function() return false end
  -- A stacking voucher leaves the League's offers once poke_cap copies are redeemed.
  -- Each redemption is counted for Run Info's voucher page.
  local redeem = def.redeem
  def.redeem = function(self, card)
    if poke_voucher_count_add then poke_voucher_count_add(self.key) end
    if redeem then return redeem(self, card) end
  end
  return def
end

-- Poke Flute wears Negative and Shiny Charm wears Shiny, drawn over the ticket like the editions they make likelier.
local function edition_draw(shaders)
  return function(self, card, layer)
    if not (card and card.children and card.children.center and G.SHADERS) then return end
    for _, key in ipairs(shaders) do
      if G.SHADERS[key] then card.children.center:draw_shader(key, nil, card.ARGS.send_to_shader) end
    end
  end
end

local function has_sticker(card)
  return card.ability.perishable or card.ability.rental
end

local function sticker_targets()
  local targets = {}
  for _, card in ipairs(G.jokers.highlighted) do
    if has_sticker(card) then targets[#targets + 1] = card end
  end
  if #targets > 0 then return targets end
  for _, card in ipairs(G.jokers.cards) do
    if has_sticker(card) then return { card } end
  end
  return targets
end

local list = {
  league_voucher(0, {
    key = 'energy',
    poke_regions_only = true,
    loc_txt = { name = 'League Energy', text = { '{C:attention}+1{} {C:pink}Energy Limit{} for all', 'Pokemon Jokers' } },
    redeem = function(self, card)
      G.GAME.poke_energy_plus = (G.GAME.poke_energy_plus or 0) + 1
    end,
  }),
  league_voucher(1, {
    key = 'pcbox',
    poke_rare = true,
    poke_cap = 5,
    draw = edition_draw({ 'negative', 'negative_shine' }),
    loc_txt = { name = 'Poke Flute', text = { '{C:dark_edition}Negative{} Pokemon are', '{C:attention}50%{} more likely' } },
    redeem = function(self, card)
      G.GAME.poke_negative_mult = (G.GAME.poke_negative_mult or 1) * 1.5
    end,
  }),
  league_voucher(2, {
    key = 'ribbon',
    poke_rare = true,
    poke_cap = 3,
    loc_txt = { name = 'Partner Ribbon', text = { '{C:attention}+1{} copy of every', '{C:attention}Tag{} you are given' } },
    redeem = function(self, card)
      G.GAME.poke_tag_copies = (G.GAME.poke_tag_copies or 0) + 1
    end,
  }),
  league_voucher(3, {
    key = 'expshare',
    poke_uncommon = true,
    poke_cap = 3,
    loc_txt = { name = 'PC Box', text = { '{C:attention}+1{} hand size' } },
    redeem = function(self, card)
      G.hand:change_size(1)
    end,
  }),
  league_voucher(4, {
    key = 'hmcase',
    poke_rare = true,
    poke_cap = 3,
    poke_eligible = function() return poke_league_hm_target() ~= nil end,
    loc_txt = { name = 'HM Case', text = { 'Lifts the ban on {C:attention}#1#{}', 'for the rest of this game' } },
    loc_vars = function(self, info_queue, card)
      local target = G.GAME and G.GAME.poke_banned_hands and poke_league_hm_target()
      return { vars = { target and localize(target, 'poker_hands') or 'your least played banned hand' } }
    end,
    redeem = function(self, card)
      local target = poke_league_hm_target()
      if not target then return end
      G.GAME.poke_hm_hands = G.GAME.poke_hm_hands or {}
      G.GAME.poke_hm_hands[target] = true
      G.GAME.poke_banned_hands[target] = nil
    end,
  }),
  league_voucher(5, {
    key = 'amulet',
    poke_regions_only = true,
    loc_txt = { name = 'Amulet Coin', text = { '{C:money}+$25{} to the', 'region-clear money cap' } },
    redeem = function(self, card)
      G.GAME.poke_money_cap_bonus = (G.GAME.poke_money_cap_bonus or 0) + 25
    end,
  }),
  league_voucher(6, {
    key = 'daycare',
    poke_rare = true,
    poke_cap = 3,
    loc_txt = { name = 'Day Care', text = { 'Every region clear keeps', '{C:attention}1{} extra Joker',
                                            '{C:inactive}(Stacks, now keeps #1#)' } },
    loc_vars = function(self, info_queue, card)
      return { vars = { poke_league_jokers_kept and poke_league_jokers_kept() or 1 } }
    end,
    redeem = function(self, card)
      G.GAME.poke_daycare = (G.GAME.poke_daycare or 0) + 1
    end,
  }),
  league_voucher(7, {
    key = 'shinycharm',
    poke_rare = true,
    poke_cap = 5,
    draw = edition_draw({ 'poke_shiny' }),
    loc_txt = { name = 'Shiny Charm', text = { '{C:attention}Shiny{} Pokemon are', '{C:attention}50%{} more likely' } },
    redeem = function(self, card)
      G.GAME.poke_shiny_mult = (G.GAME.poke_shiny_mult or 1) * 1.5
    end,
  }),
  league_voucher(8, {
    key = 'capsule',
    poke_cap = 3,
    poke_eligible = function()
      for _, card in ipairs(G.jokers.cards) do
        if has_sticker(card) then return true end
      end
      return false
    end,
    loc_txt = { name = 'Ability Capsule', text = { 'Removes {C:attention}Perishable{} and {C:attention}Rental{}',
                                                   'from selected Jokers', '{C:inactive}(Leftmost if none selected)' } },
    redeem = function(self, card)
      for _, joker in ipairs(sticker_targets()) do
        joker.ability.perishable = nil
        joker.ability.perish_tally = nil
        joker:set_rental(nil)
        SMODS.recalc_debuff(joker)
      end
    end,
  }),
  league_voucher(9, {
    key = 'bagpocket',
    poke_uncommon = true,
    poke_cap = 3,
    loc_txt = { name = 'Bag Pocket', text = { '{C:attention}+1{} consumable slot' } },
    redeem = function(self, card)
      G.E_MANAGER:add_event(Event({ func = function()
        G.consumeables.config.card_limit = G.consumeables.config.card_limit + 1
        return true
      end }))
    end,
  }),
  league_voucher(10, {
    key = 'rarecandy',
    poke_uncommon = true,
    poke_cap = 3,
    loc_txt = { name = 'Rare Candy', text = { 'Pokemon need {C:attention}1{} fewer', 'round to evolve, and {C:attention}25%{} less',
                                              'of any other evolution goal' } },
    redeem = function(self, card)
      G.GAME.poke_rare_candy = (G.GAME.poke_rare_candy or 0) + 1
      if poke_rare_candy_sync then poke_rare_candy_sync() end
    end,
  }),
  league_voucher(12, {
    key = 'ballbelt',
    poke_rare = true,
    poke_cap = 3,
    loc_txt = { name = 'Ball Belt', text = { '{C:dark_edition}+1{} Joker slot' } },
    redeem = function(self, card)
      G.E_MANAGER:add_event(Event({ func = function()
        G.jokers.config.card_limit = G.jokers.config.card_limit + 1
        return true
      end }))
    end,
  }),
  league_voucher(11, {
    key = 'gsball',
    poke_gs = true,
    poke_single = true,
    loc_txt = { name = 'GS Ball', text = { '{C:legendary}Legendary{} Pokemon can', 'appear in the shop',
                                           '{C:inactive}(#1#% per shop Joker)' } },
    loc_vars = function(self, info_queue, card)
      local rate = G.GAME and G.GAME.poke_legendary_rate or POKE_LEGENDARY_BASE_RATE
      return { vars = { math.floor(rate * 10000 + 0.5) / 100 } }
    end,
    redeem = function(self, card)
      local rate = G.GAME.poke_legendary_rate
      G.GAME.poke_legendary_rate = rate and rate * POKE_LEGENDARY_GROWTH or POKE_LEGENDARY_BASE_RATE
    end,
  }),
}

-- Hidden Power: one single-use voucher per type, in the common tier.
local HIDDEN_POWER = {
  normal   = { 'Normal', { '{C:attention}Lucky{} cards are', 'more powerful' } },
  fire     = { 'Fire', { '{C:attention}Mult{} cards are', 'more powerful' } },
  water    = { 'Water', { '{C:attention}Chips{} cards are', 'more powerful' } },
  electric = { 'Electric', { '{C:attention}Gold{} cards are', 'more powerful' } },
  grass    = { 'Grass', { '{C:attention}Seed{} and {C:attention}Flower{} cards', 'are more powerful' } },
  ice      = { 'Ice', { '{C:attention}Glass{} cards are more powerful', 'and break less often' } },
  fighting = { 'Fighting', { '{C:spectral}Spectral{} cards are', 'more powerful' } },
  poison   = { 'Poison', { '{C:attention}Hazard{} cards are', 'more powerful' } },
  ground   = { 'Ground', { '{C:planet}Planet{} cards are', 'more powerful' } },
  flying   = { 'Flying', { '{C:dark_edition}Foil{} cards are', 'more powerful' } },
  psychic  = { 'Psychic', { '{C:dark_edition}Polychrome{} cards are', 'more powerful' } },
  bug      = { 'Bug', { '{C:dark_edition}Holographic{} cards are', 'more powerful' } },
  rock     = { 'Rock', { '{C:attention}Stone{} cards are', 'more powerful' } },
  ghost    = { 'Ghost', { '{C:tarot}Tarot{} cards are', 'more powerful' } },
  dragon   = { 'Dragon', { '{C:dark_edition}Shiny{} cards are', 'more powerful' } },
  dark     = { 'Dark', { '{C:dark_edition}Negative{} playing cards', 'can appear in the shop' } },
  steel    = { 'Steel', { '{C:attention}Steel{} cards are', 'more powerful' } },
  fairy    = { 'Fairy', { '{C:attention}Wild Cards{} count as all suits', 'for suit requirements and', 'cannot be debuffed' } },
  bird     = { 'Bird', {} },
}

--- Hidden Power - Bird only turns up while MissingNo. is in your Joker slots.
local HIDDEN_POWER_ELIGIBLE = {
  bird = function() return next(SMODS.find_card('j_poke_missingno')) ~= nil end,
}

for i, t in ipairs(POKE_HP_TYPES) do
  local name, text = HIDDEN_POWER[t][1], HIDDEN_POWER[t][2]
  local def = league_voucher(i - 1, {
    key = 'hp_' .. t,
    poke_single = true,
    poke_hidden_power = t,
    poke_eligible = HIDDEN_POWER_ELIGIBLE[t],
    loc_txt = { name = 'Hidden Power - {C:gym_' .. t .. '}' .. name, text = text },
    redeem = function(self, card)
      if poke_hp_redeem then poke_hp_redeem(t) end
    end,
  })
  def.atlas = 'AtlasHiddenPower'
  if t == 'bird' then
    -- Bird glitches like Pokermon's Bird Energy: a description that keeps scrambling and a ticket that tears.
    def.loc_vars = function(self, info_queue, card)
      info_queue[#info_queue + 1] = G.P_CENTERS.e_pgc_glitched
      local strings = {
        { string = 'Buy at y0ur own r1sk?', colour = G.C.UI.TEXT_DARK }, { string = '?????', colour = G.C.JOKER_GREY },
        { string = 'ERROR', colour = G.C.CHIPS }, { string = 'MissingNo.', colour = G.C.JOKER_GREY },
        { string = 'HEX("8C8AA8")', colour = G.C.JOKER_GREY }, { string = 'B?y at your own risk', colour = G.C.MULT },
      }
      return { main_start = {
        { n = G.UIT.R, config = { align = 'cm', padding = 0.05, colour = G.C.CLEAR }, nodes = {
          { n = G.UIT.O, config = { object = DynaText(pokermon.ui.random_text(strings,
            { poke_rep_string = 'Buy at your own risk?', poke_rep_num = 6 })) } },
        } },
      } }
    end
    def.draw = function(self, card, layer)
      if poke_hp_draw_glitch then poke_hp_draw_glitch(card) end
    end
  end
  list[#list + 1] = def
end

return { name = 'League Vouchers', list = list }
