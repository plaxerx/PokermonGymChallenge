-- Gym Leader boss effects, framed as Pokemon status conditions.

POKE_GYM_EFFECTS = {}

local function effect(key, def)
  def.key = key
  POKE_GYM_EFFECTS[key] = def
  return def
end

-- ---------------------------------------------------------------- pure data

--- The Wall.
effect('fortress', {
  status = 'Fortress', colour = 'attention', text = { 'Very large Blind' },
  mult = 4,
  disable = function(self, blind)
    blind.chips = blind.chips / 2
    blind.chip_text = number_format(blind.chips)
  end,
})

--- The Plant.
effect('wither', {
  status = 'Wither', colour = 'gym_grass', text = { 'All face cards are debuffed' },
  config = { is_face = 'face' },
})

--- The Psychic.
effect('focus', {
  status = 'Focus', colour = 'blue', text = { 'Must play {C:attention}5{} cards' },
  config = { h_size_ge = 5 },
})

--- The Club / Goad / Head / Window.
for suit, label in pairs({ Clubs = 'Clubs', Spades = 'Spades',
                           Hearts = 'Hearts', Diamonds = 'Diamonds' }) do
  effect('seal_' .. suit:lower(), {
    status = 'Seal', colour = 'attention', text = { 'All {C:attention}' .. label .. '{} cards are debuffed' },
    config = { suit = suit },
  })
end

-- ------------------------------------------------------- one-shot on setting

-- The Manacle.
effect('freeze', {
  status = 'Freeze', colour = 'gym_ice', text = { '{C:attention}-1{} hand size' },
  set_blind = function(self, blind) G.hand:change_size(-1) end,
  defeat    = function(self, blind)
    if not blind.disabled then G.hand:change_size(1) end
  end,
  disable   = function(self, blind) G.hand:change_size(1) end,
})

--- The Water.
effect('drought', {
  status = 'Drought', colour = 'gym_water', text = { 'Start with {C:attention}0{} discards' },
  set_blind = function(self, blind)
    blind.poke_discards_sub = G.GAME.current_round.discards_left
    ease_discard(-blind.poke_discards_sub)
  end,
  disable = function(self, blind)
    ease_discard(blind.poke_discards_sub or 0)
  end,
})

--- The Needle.
effect('constrict', {
  status = 'Constrict', colour = 'red', text = { 'Play only {C:attention}1{} hand' },
  set_blind = function(self, blind)
    blind.poke_hands_sub = G.GAME.round_resets.hands - 1
    ease_hands_played(-blind.poke_hands_sub)
  end,
  disable = function(self, blind)
    ease_hands_played(blind.poke_hands_sub or 0)
  end,
})

-- ------------------------------------------------------------ scoring hooks

--- The Flint.
effect('burn', {
  status = 'Burn', colour = 'gym_fire', text = { 'Base Chips and Mult are {C:attention}halved' },
  modify_hand = function(self, blind, cards, poker_hands, text, mult, hand_chips)
    blind.triggered = true
    return math.max(math.floor(mult * 0.5 + 0.5), 1),
           math.max(math.floor(hand_chips * 0.5 + 0.5), 0), true
  end,
})

--- The Tooth.
effect('poison', {
  status = 'Poison', colour = 'gym_poison', text = { 'Lose {C:money}$1{} per card played' },
  press_play = function(self, blind)
    G.E_MANAGER:add_event(Event({ trigger = 'after', delay = 0.2, func = function()
      for i = 1, #G.play.cards do
        G.E_MANAGER:add_event(Event({ func = function()
          G.play.cards[i]:juice_up(); return true
        end }))
        ease_dollars(-1)
        delay(0.23)
      end
      return true
    end }))
    blind.triggered = true
    return true
  end,
})

-- The Arm.
effect('weaken', {
  status = 'Weaken', colour = 'gym_fighting', text = { 'Decrease level of played poker hand' },
  debuff_hand = function(self, blind, cards, hand, handname, check)
    blind.triggered = false
    if G.GAME.hands[handname] and G.GAME.hands[handname].level > 1 then
      blind.triggered = true
      if not check then
        level_up_hand(blind.children.animatedSprite, handname, nil, -1)
        blind:wiggle()
      end
    end
  end,
})

-- The Ox.
effect('leech', {
  status = 'Leech', colour = 'money',
  text = { 'Playing {C:attention}#1#{}', 'sets money to {C:money}$0' },
  -- Guarded: Blind descriptions also render in the collection.
  vars = function(blind)
    local most = G.GAME and G.GAME.current_round
      and G.GAME.current_round.most_played_poker_hand
    return { most and localize(most, 'poker_hands') or localize('High Card', 'poker_hands') }
  end,
  debuff_hand = function(self, blind, cards, hand, handname, check)
    blind.triggered = false
    if handname == G.GAME.current_round.most_played_poker_hand then
      blind.triggered = true
      if not check then
        ease_dollars(-G.GAME.dollars, true)
        blind:wiggle()
      end
    end
  end,
})

-- --------------------------------------------------------------- face down

--- Vanilla unflips and clears `wheel_flipped` in `Blind:disable`.
local function flip_cleanup(self, blind)
  for i = 1, #G.hand.cards do
    if G.hand.cards[i].facing == 'back' then G.hand.cards[i]:flip() end
  end
  for _, v in pairs(G.playing_cards) do v.ability.wheel_flipped = nil end
end

--- The House.
effect('sleep', {
  status = 'Sleep', colour = 'inactive', text = { 'First hand is drawn face down' },
  stay_flipped = function(self, blind, area, card)
    return area == G.hand
       and G.GAME.current_round.hands_played == 0
       and G.GAME.current_round.discards_used == 0
  end,
  defeat = flip_cleanup, disable = flip_cleanup,
})

-- The Wheel.
effect('confuse', {
  status = 'Confusion', colour = 'gym_psychic',
  text = { '{C:attention}#1#{} in {C:attention}#2#{} cards drawn face down' },
  vars = function(blind)
    if blind and SMODS.get_probability_vars then
      local n, d = SMODS.get_probability_vars(blind, 1, 7, 'wheel')
      return { n, d }
    end
    return { 1, 7 }
  end,
  stay_flipped = function(self, blind, area, card)
    if area ~= G.hand then return false end
    if SMODS.pseudorandom_probability then
      return SMODS.pseudorandom_probability(blind, pseudoseed('poke_confuse'), 1, 7, 'wheel')
    end
    return pseudorandom('poke_confuse') < 1 / 7
  end,
  defeat = flip_cleanup, disable = flip_cleanup,
})

--- The Mark.
effect('shroud', {
  status = 'Shroud', colour = 'gym_ghost', text = { 'All face cards are drawn face down' },
  stay_flipped = function(self, blind, area, card)
    return area == G.hand and card:is_face(true)
  end,
  defeat = flip_cleanup, disable = flip_cleanup,
})

-- --------------------------------------------------------------- stateful

-- Cerulean Bell.
effect('attract', {
  status = 'Attract', colour = 'pink', text = { 'Forces {C:attention}1{} card to always be selected' },
  drawn_to_hand = function(self, blind)
    local any_forced = nil
    for k, v in ipairs(G.hand.cards) do
      if v.ability.forced_selection then any_forced = true end
    end
    if not any_forced then
      G.hand:unhighlight_all()
      local forced_card = pseudorandom_element(G.hand.cards, pseudoseed('poke_attract'))
      if forced_card then
        forced_card.ability.forced_selection = true
        G.hand:add_to_highlighted(forced_card)
      end
    end
  end,
  -- Vanilla clears on disable only; we also clear on defeat (see file header).
  defeat = function(self, blind)
    for k, v in ipairs(G.playing_cards) do v.ability.forced_selection = nil end
  end,
  disable = function(self, blind)
    for k, v in ipairs(G.playing_cards) do v.ability.forced_selection = nil end
  end,
})

-- Crimson Heart.
effect('paralyse', {
  status = 'Paralysis', colour = 'gym_electric', text = { '{C:attention}1{} random Joker disabled', 'each hand' },
  press_play = function(self, blind)
    if G.jokers.cards[1] then
      blind.triggered = true
      blind.prepped = true
    end
  end,
  drawn_to_hand = function(self, blind)
    if not (blind.prepped and G.jokers.cards[1]) then return end
    local prev_chosen_set = {}
    local fallback_jokers = {}
    local jokers = {}
    for i = 1, #G.jokers.cards do
      if G.jokers.cards[i].ability.poke_paralysed then
        prev_chosen_set[G.jokers.cards[i]] = true
        G.jokers.cards[i].ability.poke_paralysed = nil
        if G.jokers.cards[i].debuff then SMODS.recalc_debuff(G.jokers.cards[i]) end
      end
    end
    for i = 1, #G.jokers.cards do
      if not G.jokers.cards[i].debuff then
        if not prev_chosen_set[G.jokers.cards[i]] then
          jokers[#jokers + 1] = G.jokers.cards[i]
        end
        table.insert(fallback_jokers, G.jokers.cards[i])
      end
    end
    if #jokers == 0 then jokers = fallback_jokers end
    local _card = pseudorandom_element(jokers, pseudoseed('poke_paralyse'))
    if _card then
      _card.ability.poke_paralysed = true
      SMODS.recalc_debuff(_card)
      _card:juice_up()
      blind:wiggle()
    end
  end,
  recalc_debuff = function(self, blind, card, from_blind)
    if card.area == G.jokers and card.ability.poke_paralysed then return true end
    return false
  end,
  defeat = function(self, blind)
    if not G.jokers then return end
    for _, v in ipairs(G.jokers.cards) do
      v.ability.poke_paralysed = nil
      SMODS.recalc_debuff(v)
    end
  end,
  disable = function(self, blind)
    if not G.jokers then return end
    for _, v in ipairs(G.jokers.cards) do
      v.ability.poke_paralysed = nil
      SMODS.recalc_debuff(v)
    end
  end,
})

-- The Hook.
effect('swarm', {
  status = 'Swarm', colour = 'gym_bug', text = { 'Discards {C:attention}2{} random cards', 'per hand played' },
  press_play = function(self, blind)
    G.E_MANAGER:add_event(Event({ func = function()
      local any_selected = nil
      local _cards = {}
      for k, v in ipairs(G.hand.cards) do
        _cards[#_cards + 1] = v
      end
      for i = 1, 2 do
        if G.hand.cards[i] then
          local selected_card, card_key = pseudorandom_element(_cards, pseudoseed('poke_swarm'))
          G.hand:add_to_highlighted(selected_card, true)
          table.remove(_cards, card_key)
          any_selected = true
          play_sound('card1', 1)
        end
      end
      if any_selected then G.FUNCS.discard_cards_from_highlighted(nil, true) end
      return true
    end }))
    blind.triggered = true
    delay(0.7)
    return true
  end,
})

-- ============================================================ Nuzlocke Mode
-- Nuzlocke Mode's statuses. Mechanics are borrowed from All in Jest and Cryptid boss blinds, written fresh here.

--- Per-Blind state, kept on G.GAME so a save mid-round keeps it.
local function state()
  G.GAME.poke_fx_state = G.GAME.poke_fx_state or {}
  return G.GAME.poke_fx_state
end

--- Clears the per-Blind state; the gym Blind calls it on set, defeat and disable.
poke_gym_reset_state = function()
  if G.GAME then G.GAME.poke_fx_state = {} end
end

local function big(x) return (to_big and to_big(x)) or x end

local function plain(x)
  if type(x) == 'table' then return (to_number and to_number(x)) or tonumber(tostring(x)) or 0 end
  return x or 0
end

--- The Blind's 1X size, recorded on set so growth scales with the Blind itself.
local function record_base(blind)
  state().base = blind.chips / math.max(blind.mult or 1, 0.001)
end

local function grow_blind(blind, amount)
  blind.chips = blind.chips + amount
  blind.chip_text = number_format(blind.chips)
  blind:wiggle()
end

local function recalc_playing_cards()
  for _, card in ipairs(G.playing_cards or {}) do SMODS.recalc_debuff(card) end
end

--- Debuffs a hand that holds none of the given suits.
local function needs_suit(suits)
  return function(self, blind, cards)
    blind.triggered = false
    for _, card in ipairs(cards) do
      for _, suit in ipairs(suits) do
        if card:is_suit(suit) then return false end
      end
    end
    blind.triggered = true
    return true
  end
end

--- How many of the played cards would score, Splash and always-scoring cards included.
local function scoring_count(cards)
  if next(SMODS.find_card('j_splash')) then return #cards end
  local _, _, _, scoring = G.FUNCS.get_poker_hand_info(cards)
  local in_hand = {}
  for _, card in ipairs(scoring or {}) do in_hand[card] = true end
  local n = 0
  for _, card in ipairs(cards) do
    if (in_hand[card] or SMODS.always_scores(card)) and not SMODS.never_scores(card) then n = n + 1 end
  end
  return n
end

local function locked_hand_text(blind, hand)
  return blind.loc_debuff_text .. (hand and (' [' .. localize(hand, 'poker_hands') .. ']') or '')
end

--- Day.
effect('sunny_day', {
  status = 'Sunny Day', colour = 'gym_fire',
  text = { 'Hand must contain a', '{C:hearts}Heart{} or {C:diamonds}Diamond' },
  debuff_hand = needs_suit({ 'Hearts', 'Diamonds' }),
})

--- Dagger.
effect('rain_dance', {
  status = 'Rain Dance', colour = 'gym_water',
  text = { 'Hand must contain a', '{C:spades}Spade{} or {C:clubs}Club' },
  debuff_hand = needs_suit({ 'Spades', 'Clubs' }),
})

--- Elk, narrowed to the move's own rule: never the same poker hand twice in a row.
effect('torment', {
  status = 'Torment', colour = 'gym_dark',
  text = { 'Cannot play the same', 'poker hand twice in a row' },
  debuff_hand = function(self, blind, cards, hand, handname, check)
    local s = state()
    blind.triggered = s.last_hand == handname
    if blind.triggered then return true end
    if not check then s.last_hand = handname end
  end,
  debuff_text = function(blind) return locked_hand_text(blind, state().last_hand) end,
})

--- God.
effect('taunt', {
  status = 'Taunt', colour = 'gym_dark', text = { 'Every played card', 'must score' },
  debuff_hand = function(self, blind, cards)
    blind.triggered = scoring_count(cards) < #cards
    return blind.triggered
  end,
})

--- Silence.
effect('embargo', {
  status = 'Embargo', colour = 'gym_dark', text = { 'Scored cards cannot', 'be retriggered' },
})

local calculate_repetitions_ref = SMODS.calculate_repetitions
SMODS.calculate_repetitions = function(card, context, reps)
  if context.cardarea == G.play and poke_gym_active and poke_gym_active('embargo') then return end
  return calculate_repetitions_ref(card, context, reps)
end

--- Rubber Duck: hand levels are the stat changes Haze resets.
effect('haze', {
  status = 'Haze', colour = 'gym_ice', text = { 'Poker hands score', 'as {C:attention}level 1' },
  modify_hand = function(self, blind, cards, poker_hands, text, mult, hand_chips)
    local hand = G.GAME.hands[text]
    if not hand or plain(hand.level) <= 1 then return mult, hand_chips, false end
    blind.triggered = true
    return hand.s_mult, hand.s_chips, true
  end,
})

--- Dragon.
effect('mean_look', {
  status = 'Mean Look', colour = 'gym_ghost', text = { 'No cards are drawn until', 'your hand is empty' },
  calculate = function(self, blind, context)
    if context.drawing_cards and G.STATE == G.STATES.DRAW_TO_HAND and #G.hand.cards > 0 then
      return { cards_to_draw = 0 }
    end
  end,
})

--- Horror.
effect('perish_song', {
  status = 'Perish Song', colour = 'gym_ghost', text = { 'Final hand makes a random', 'Joker {C:attention}Perishable' },
  calculate = function(self, blind, context)
    if not (context.after and G.GAME.current_round.hands_left <= 0) then return end
    local pool = {}
    for _, joker in ipairs(G.jokers.cards) do
      if not joker.ability.perishable and not joker.ability.eternal and joker.config.center.perishable_compat then
        pool[#pool + 1] = joker
      end
    end
    local target = pseudorandom_element(pool, pseudoseed('pgc_perish_song'))
    if not target then return end
    blind.triggered = true
    G.E_MANAGER:add_event(Event({ func = function()
      target:set_perishable(true)
      target:juice_up()
      blind:wiggle()
      return true
    end }))
  end,
})

--- Nostalgic Arm.
effect('gravity', {
  status = 'Gravity', colour = 'gym_psychic', text = { 'Must play {C:attention}4{} or', 'fewer cards' },
  config = { h_size_le = 4 },
})

--- The Trick.
effect('trick', {
  status = 'Trick', colour = 'gym_psychic', text = { 'After each hand, cards held', 'in hand flip face down' },
  calculate = function(self, blind, context)
    if not context.after then return end
    G.E_MANAGER:add_event(Event({ func = function()
      for _, card in ipairs(G.hand.cards) do
        if card.facing == 'front' then card:flip() end
      end
      return true
    end }))
  end,
  defeat = flip_cleanup, disable = flip_cleanup,
})

--- Lemon Trophy.
effect('trick_room', {
  status = 'Trick Room', colour = 'gym_psychic', text = { 'Mult cannot exceed Chips' },
  calculate = function(self, blind, context)
    if not context.final_scoring_step then return end
    local chips, mult = SMODS.get_scoring_parameter('chips'), SMODS.get_scoring_parameter('mult')
    if big(mult) > big(chips) then
      blind.triggered = true
      return { mult = chips - mult, remove_default_message = true,
               message = 'Trick Room', colour = G.C.SECONDARY_SET.Planet }
    end
  end,
})

--- Turquoise Tornado.
effect('sand_attack', {
  status = 'Sand Attack', colour = 'gym_ground',
  text = { '{C:green}#1# in #2#{} chance a', 'hand misses and scores nothing' },
  vars = function(blind)
    if blind and SMODS.get_probability_vars then
      local n, d = SMODS.get_probability_vars(blind, 1, 4, 'pgc_sand_attack')
      return { n, d }
    end
    return { 1, 4 }
  end,
  debuff_hand = function(self, blind, cards, hand, handname, check)
    blind.triggered = false
    if check then return false end
    local missed = SMODS.pseudorandom_probability(blind, 'pgc_sand_attack', 1, 4, 'pgc_sand_attack')
    state().missed = missed
    blind.triggered = missed
    return missed
  end,
  debuff_text = function(blind) return state().missed and 'Missed!' or blind.loc_debuff_text end,
})

--- Field: discarding clears the hazard; running out of discards clears it too, so it never locks a round.
POKE_STEALTH_ROCK_CARDS = 5
local function rocks_cleared()
  local s = state()
  return s.rocks_cleared or (G.GAME.current_round.discards_left or 0) <= 0
end

effect('stealth_rock', {
  status = 'Stealth Rock', colour = 'gym_rock',
  text = { 'All cards are debuffed until', '{C:attention}' .. POKE_STEALTH_ROCK_CARDS .. '{} cards are discarded' },
  recalc_debuff = function(self, blind, card)
    return card.playing_card and not rocks_cleared() or false
  end,
  calculate = function(self, blind, context)
    if not context.discard then return end
    local s = state()
    s.rocks = (s.rocks or 0) + 1
    if s.rocks >= POKE_STEALTH_ROCK_CARDS and not s.rocks_cleared then
      s.rocks_cleared = true
      blind.triggered = true
      G.E_MANAGER:add_event(Event({ func = function() recalc_playing_cards(); blind:wiggle(); return true end }))
    end
  end,
  drawn_to_hand = function(self, blind) recalc_playing_cards() end,
})

--- Manacle, scaled each hand: the move slows the field a little more every turn.
local function restore_web(self, blind)
  local s = state()
  if (s.web or 0) > 0 then G.hand:change_size(s.web) end
  s.web = 0
end

effect('sticky_web', {
  status = 'Sticky Web', colour = 'gym_bug', text = { '{C:attention}-1{} hand size after', 'each hand played' },
  calculate = function(self, blind, context)
    if not context.after or G.hand.config.card_limit <= 1 then return end
    local s = state()
    s.web = (s.web or 0) + 1
    blind.triggered = true
    G.hand:change_size(-1)
  end,
  defeat = restore_web, disable = restore_web,
})

--- Groan.
effect('leech_seed', {
  status = 'Leech Seed', colour = 'gym_grass', text = { 'Blind grows {C:attention}+1X{} base', 'after each hand played' },
  mult = 1,
  set_blind = function(self, blind) record_base(blind) end,
  drawn_to_hand = function(self, blind)
    local s = state()
    if not s.base then record_base(blind) end
    local played = G.GAME.current_round.hands_played
    if played > (s.seeded or 0) then
      grow_blind(blind, s.base * (played - (s.seeded or 0)))
      s.seeded = played
      blind.triggered = true
    end
  end,
  disable = function(self, blind)
    local s = state()
    if s.base then
      blind.chips = s.base
      blind.chip_text = number_format(blind.chips)
    end
  end,
})

--- Thorn.
effect('iron_defense', {
  status = 'Iron Defense', colour = 'gym_steel', text = { 'All Enhanced cards', 'are debuffed' },
  recalc_debuff = function(self, blind, card)
    return card.playing_card and card.config.center.set == 'Enhanced' or false
  end,
})

--- Arrow.
effect('outrage', {
  status = 'Outrage', colour = 'gym_dragon',
  text = { 'Each hand must outscore', 'the last {C:inactive}(#1#)' },
  vars = function(blind)
    local bar = G.GAME and G.GAME.poke_fx_state and G.GAME.poke_fx_state.outrage_bar
    return { bar and number_format(bar) or '0' }
  end,
  calculate = function(self, blind, context)
    local s = state()
    if context.final_scoring_step then
      s.outrage_missed = nil
      if s.outrage_bar and big(SMODS.calculate_round_score()) <= big(s.outrage_bar) then
        s.outrage_missed = true
        blind.triggered = true
        return { xmult = 0, remove_default_message = true, message = 'Missed!', colour = G.C.RED }
      end
    elseif context.after and not s.outrage_missed then
      s.outrage_bar = SMODS.calculate_round_score()
    end
  end,
})

--- Bird, across the whole row.
effect('whirlwind', {
  status = 'Whirlwind', colour = 'gym_flying', text = { 'Jokers are shuffled', 'before each hand scores' },
  press_play = function(self, blind)
    if #G.jokers.cards < 2 then return end
    G.E_MANAGER:add_event(Event({ func = function()
      G.jokers:unhighlight_all()
      G.jokers:shuffle('pgc_whirlwind')
      play_sound('cardSlide1', 0.9)
      return true
    end }))
    blind.triggered = true
    return true
  end,
})

--- Steed.
local function thaw(self, blind)
  for _, card in ipairs(G.playing_cards or {}) do
    if card.ability.poke_frostbite then
      card.ability.poke_frostbite = nil
      SMODS.recalc_debuff(card)
    end
  end
end

effect('frostbite', {
  status = 'Frostbite', colour = 'gym_ice', text = { 'Playing a hand debuffs', 'all cards held in hand' },
  press_play = function(self, blind)
    for _, card in ipairs(G.hand.cards) do
      card.ability.poke_frostbite = true
      SMODS.recalc_debuff(card)
    end
    blind.triggered = #G.hand.cards > 0
    return blind.triggered
  end,
  recalc_debuff = function(self, blind, card)
    return card.ability.poke_frostbite and true or false
  end,
  defeat = thaw, disable = thaw,
})

--- Neck.
effect('bind', {
  status = 'Bind', colour = 'gym_water', text = { 'Discard only {C:attention}1{} card', 'at a time' },
})

local can_discard_ref = G.FUNCS.can_discard
G.FUNCS.can_discard = function(e)
  can_discard_ref(e)
  if #G.hand.highlighted > 1 and poke_gym_active and poke_gym_active('bind') then
    e.config.colour = G.C.UI.BACKGROUND_INACTIVE
    e.config.button = nil
  end
end

--- Hoard, capped so one huge overkill can at most double the Leader.
effect('counter', {
  status = 'Counter', colour = 'gym_fighting',
  text = { "Excess score from this Ante's", 'Blinds is added {C:inactive}(up to X1)' },
  set_blind = function(self, blind)
    record_base(blind)
    local excess = plain(G.GAME.poke_ante_excess or 0)
    if excess <= 0 then return end
    local base = plain(state().base)
    grow_blind(blind, math.min(excess, base))
    blind.triggered = true
  end,
})

--- Records the score each Small and Big Blind was beaten by; beating the Leader starts the count again.
poke_gym_track_excess = function()
  if G.GAME.poke_excess_round == G.GAME.round or not G.GAME.blind then return end
  G.GAME.poke_excess_round = G.GAME.round
  if G.GAME.blind.boss then
    G.GAME.poke_ante_excess = 0
    return
  end
  local over = plain(G.GAME.chips) - plain(G.GAME.blind.chips)
  if over > 0 then G.GAME.poke_ante_excess = plain(G.GAME.poke_ante_excess or 0) + over end
end

--- Moon, as Slaking's ability: every second hand loafs.
effect('truant', {
  status = 'Truant', colour = 'gym_normal', text = { 'Every {C:attention}2nd{} hand', 'is debuffed' },
  debuff_hand = function(self, blind)
    blind.triggered = G.GAME.current_round.hands_played % 2 == 1
    return blind.triggered
  end,
  debuff_text = function(blind) return 'Loafing around!' end,
})

-- ------------------------------------------------- vanilla Boss Blinds

--- The Eye.
effect('imprison', {
  status = 'Imprison', colour = 'gym_psychic', text = { 'No repeat poker hands', 'this round' },
  debuff_hand = function(self, blind, cards, hand, handname, check)
    local s = state()
    s.used = s.used or {}
    blind.triggered = s.used[handname] and true or false
    if blind.triggered then return true end
    if not check then s.used[handname] = true end
  end,
})

--- The Mouth.
effect('encore', {
  status = 'Encore', colour = 'gym_normal', text = { 'Play only {C:attention}1{} poker hand', 'this round' },
  debuff_hand = function(self, blind, cards, hand, handname, check)
    local s = state()
    blind.triggered = s.only_hand ~= nil and s.only_hand ~= handname
    if blind.triggered then return true end
    if not check then s.only_hand = handname end
  end,
  debuff_text = function(blind) return locked_hand_text(blind, state().only_hand) end,
})

--- The Pillar.
effect('spite', {
  status = 'Spite', colour = 'gym_ghost', text = { 'Cards played this Ante', 'are debuffed' },
  recalc_debuff = function(self, blind, card)
    return card.playing_card and card.ability.played_this_ante and true or false
  end,
})

--- The Fish.
effect('smokescreen', {
  status = 'Smokescreen', colour = 'inactive', text = { 'Cards drawn face down after', 'each hand played' },
  press_play = function(self, blind) state().smoke = true end,
  stay_flipped = function(self, blind, area) return area == G.hand and state().smoke or false end,
  drawn_to_hand = function(self, blind) state().smoke = nil end,
  defeat = flip_cleanup, disable = flip_cleanup,
})

--- The Serpent.
effect('rock_tomb', {
  status = 'Rock Tomb', colour = 'gym_rock', text = { 'After Play or Discard, draw', 'at most {C:attention}3{} cards' },
  calculate = function(self, blind, context)
    local round = G.GAME.current_round
    if context.drawing_cards and G.STATE == G.STATES.DRAW_TO_HAND
        and (round.hands_played > 0 or round.discards_used > 0) then
      return { cards_to_draw = math.min(context.amount or 3, 3) }
    end
  end,
})

--- Verdant Leaf.
effect('curse', {
  status = 'Curse', colour = 'gym_ghost', text = { 'All cards are debuffed until', '{C:attention}1{} Joker is sold' },
  recalc_debuff = function(self, blind, card) return card.playing_card and true or false end,
  calculate = function(self, blind, context)
    if context.selling_card and context.card and context.card.ability.set == 'Joker' then
      blind:disable()
    end
  end,
})

--- Violet Vessel.
effect('gigantamax', {
  status = 'Gigantamax', colour = 'red', text = { 'Massive Blind' },
  mult = 6,
  disable = function(self, blind)
    blind.chips = blind.chips / 3
    blind.chip_text = number_format(blind.chips)
  end,
})

--- Amber Acorn.
effect('double_team', {
  status = 'Double Team', colour = 'gym_normal', text = { 'Flips and shuffles', 'all Joker cards' },
  set_blind = function(self, blind)
    if #G.jokers.cards == 0 then return end
    G.jokers:unhighlight_all()
    for _, joker in ipairs(G.jokers.cards) do joker:flip() end
    if #G.jokers.cards < 2 then return end
    G.E_MANAGER:add_event(Event({ trigger = 'after', delay = 0.2, func = function()
      for _, pitch in ipairs({ 0.85, 1.15, 1 }) do
        G.E_MANAGER:add_event(Event({ func = function()
          G.jokers:shuffle('pgc_double_team'); play_sound('cardSlide1', pitch); return true
        end }))
        delay(0.15)
      end
      return true
    end }))
  end,
})

-- ------------------------------------------------------------- lookup

--- Whether the League run in progress plays Nuzlocke Mode; outside a run, the config decides.
poke_master_mode = function()
  if G.GAME and G.GAME.modifiers and G.GAME.modifiers.poke_league then
    return G.GAME.poke_master_mode == true
  end
  return (PGC and PGC.config and PGC.config.master_mode) == true
end

--- The effect key a roster entry carries in the active mode.
poke_gym_effect_key = function(entry)
  if not entry then return nil end
  return poke_master_mode() and POKE_MASTER_EFFECTS and POKE_MASTER_EFFECTS[entry.key] or entry.effect
end

--- The effect key of the gym Blind being fought, or nil.
poke_gym_current_effect = function()
  local blind = G.GAME and G.GAME.blind
  local def = blind and not blind.disabled and blind.config and blind.config.blind
  return def and def.poke_gym_entry and poke_gym_effect_key(def.poke_gym_entry) or nil
end

poke_gym_active = function(key)
  return poke_gym_current_effect() == key
end

--- Look up the effect a Blind should carry, or nil.
poke_gym_effect = function(key)
  return key and POKE_GYM_EFFECTS[key] or nil
end
