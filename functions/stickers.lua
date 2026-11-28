-- Deck and sleeve win stickers numbered by regions cleared: the highest Ball stake won picks the ball, then the
-- most regions cleared at that stake picks the tag (2 to 8, infinity for all nine).

--- The shared sticker sprite for a Ball stake and a regions count, built on first use.
local function numbered_key(stake, regions)
  local row = POKE_BALL_STAKE_ROWS and POKE_BALL_STAKE_ROWS[stake]
  if not row or not regions or regions < 2 then return nil end
  local col = regions >= POKE_LEAGUE_GENS and 7 or (regions - 2)
  local key = 'pgc_ball_' .. row .. '_' .. col
  if not G.shared_stickers[key] then
    local atlas = SMODS.get_atlas('pgc_pokeball_stickers_numbered')
    if not atlas then return nil end
    G.shared_stickers[key] = SMODS.create_sprite(0, 0, G.CARD_W, G.CARD_H, atlas, { x = col, y = row })
  end
  return key
end

--- The stake whose plain sticker this is.
local function stake_of(sticker)
  for key, s in pairs(G.sticker_map or {}) do
    if type(key) == 'string' and s == sticker then return key end
  end
end

--- The numbered sticker standing in for a plain one, if this deck or sleeve has a record at that stake.
local function league_sticker(book, key, sticker)
  local stake = sticker and stake_of(sticker)
  local regions = stake and book and book[key] and book[key][stake]
  return regions and numbered_key(stake, regions) or nil
end

local function records(kind)
  local profile = G.PROFILES and G.SETTINGS and G.PROFILES[G.SETTINGS.profile]
  local book = profile and profile.pgc_regions
  return book and book[kind]
end

local deck_sticker_ref = get_deck_win_sticker
function get_deck_win_sticker(center)
  local sticker = deck_sticker_ref(center)
  return (center and league_sticker(records('decks'), center.key, sticker)) or sticker
end

--- The sleeve a CardSleeves card shows, matched by its back sprite (CardSleeves keeps the key to itself).
local function sleeve_key_of(card)
  local back = card.children and card.children.back
  if not (back and back.atlas and back.sprite_pos) then return nil end
  for _, sleeve in ipairs(G.P_CENTER_POOLS.Sleeve or {}) do
    if G.ASSET_ATLAS[sleeve.atlas] == back.atlas and sleeve.pos
        and sleeve.pos.x == back.sprite_pos.x and sleeve.pos.y == back.sprite_pos.y then
      return sleeve.key
    end
  end
end

-- CardSleeves sets a sleeve card's sticker from a local function; the plain sticker is swapped as the card draws,
-- once per sleeve shown (a new sleeve gets a new back sprite).
local card_draw_ref = Card.draw
function Card:draw(layer)
  if self.params and self.params.sleeve_card and self.sticker then
    local seen = tostring(self.children.back) .. self.sticker
    if self.pgc_sleeve_seen ~= seen then
      local key = sleeve_key_of(self)
      local mine = key and league_sticker(records('sleeves'), key, self.sticker)
      if mine then self.sticker = mine end
      self.pgc_sleeve_seen = tostring(self.children.back) .. self.sticker
    end
  end
  return card_draw_ref(self, layer)
end
