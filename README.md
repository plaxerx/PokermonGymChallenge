# Pokermon: Gym Challenge

A retooled Balatro experience to complement [Pokermon](https://github.com/InertSteak/Pokermon) by InertSteak. New antes and region-based trainer battles alongside a new Endless mode!

> **Alpha 0.2.0, for review and testing.** Expect bugs and unfinished balance. Saves may not carry over between alpha builds.
>
> **All art is currently borrowed placeholder art.** Anything carrying a **PH** mark, along with the trainer and Gym Leader sprites, is temporary and will be replaced before any wider release.

## Requirements

- [Balatro](https://www.playbalatro.com/)
- [Lovely](https://github.com/ethangreen-dev/lovely-injector)
- [Steamodded](https://github.com/Steamodded/smods) `>= 26.829.0`
- [Pokermon](https://github.com/InertSteak/Pokermon) `>= 3.9.1`

## Installation

Download this repository and place its contents in a folder inside your Balatro mods directory:

```
%APPDATA%/Balatro/Mods/PokermonGymChallenge/
```

Then start a run on any of the four **Poké Ball stakes**.

## What it adds

### The League

Four stakes form their own branch alongside vanilla's. Each one adds to the ball below it.

| Stake | Adds |
|---|---|
| Poké Ball | The League itself, 6 Joker slots, Pokémon-only content |
| Great Ball | Jokers cost $1 more, stronger Blind sizes |
| Ultra Ball | -1 Hand, stronger ante scaling |
| Master Ball | -1 hand size, stronger Blind sizes and ante scaling, Negative Jokers give no slot but ignore type disadvantage, New Game+ challenges carry over |

A region is thirteen antes: eight Gyms, the Elite Four, then the Champion. There are nine regions, drawn in an order set by the run's seed. After the ninth Champion the run goes Endless: every ante draws a random Gym Leader, Elite Four member or Champion from all nine regions, and the Small and Big Blind trainers each roll their own type, so types shift blind to blind. The Leader pool reshuffles once all 117 have been fought. Endless lifts the League's rules: Boss rerolls (Boss Tag, Director's Cut, Retcon) draw a new Leader, the -Ante vouchers return from ante 120, banned hands and challenges are cleared, League Energy and Amulet Coin stop appearing, and once the remaining League vouchers are bought the shop goes back to vanilla's Blank.

Decks and sleeves remember how far they got. The win sticker shows your highest Ball stake, and a tag on it counts the regions cleared at that stake: 2 to 8, then ∞ for all nine. A higher stake always takes the sticker, so a Great Ball 2 replaces a Poké Ball 8.

- **Type matchups** apply for the whole ante. Pokémon the Leader is weak to have their values doubled, resisted ones are halved, and immune ones are debuffed.
- **Boss effects** are vanilla Boss Blind effects framed as status conditions: Crimson Heart is Paralysis, The Flint is Burn, The Manacle is Freeze.
- **Small and Big Blinds** are the Gym's trainers. The Elite Four and Champion are fought alone, and Champions change type every hand.
- -1 Ante and Boss reroll vouchers are removed. Every ante is a gym.

### New Game+

Clearing a region starts the next one at 10x Blind size, and it costs you:

- You keep your selected Joker and consumable (or the leftmost), plus anything Eternal.
- Money is capped at $25 per region cleared.
- Your deck resets to 52. Your last played hand and the cards held beside it stay, and random cards fill the rest: 25% enhanced, 10% editioned, 10% sealed. Negative cards don't count toward the 52.
- Your most played hand is banned, then your top two in the next region, and so on. Banned hands are greyed out in Run Info and score nothing.
- One random **challenge** takes hold for the region. On Master Ball they stack. See the **Challenges** tab in Run Info.

| Challenge | Effect |
|---|---|
| Obedience | Jokers past slot 3 are debuffed; each badge unlocks one more |
| Distortion | Joker order shuffles after each hand is played |
| Fashion Week | A random edition is debuffed each ante |
| Day/Night | Antes alternate: face cards, then number cards are debuffed |
| Seasons | One suit is debuffed each ante, in rotation |
| Truths and Ideals | Antes alternate: even cards, then odd cards are debuffed |
| Dive | 1 in 4 cards are drawn face down |
| Snowbound | -1 hand size, hand or discard, rotating each ante |
| Unown | Card chip values are randomized each ante, from 1 to 26 |
| Rocket Radio | Shop prices are 50% higher |
| Wild Area | Rerolls cost $2 more |
| Weather | Type effectiveness is doubled |
| Inverse | The type chart is flipped |
| Terastal | Gym Leaders change type every hand |
| Fog | The boss's type is hidden until you select a Blind |
| Totem Aura | Boss Blinds are x1.5 |
| Dynamax | Blinds are x3, and Chips and Mult balance after scoring |
| Crowd | A Medium Blind comes before each Big Blind |

### League vouchers

Once every other voucher is bought, the shop stops offering Blanks and draws from these instead. Most can be bought more than once, up to the cap shown; a voucher at its cap stops being offered.

| Voucher | Odds | Cap | Effect |
|---|---|---|---|
| League Energy | Common | None | +1 Energy Limit for all Pokémon Jokers |
| Amulet Coin | Common | None | +$25 to the region-clear money cap |
| Ability Capsule | Common | 3 | Removes Perishable and Rental from selected Jokers |
| Rare Candy | Uncommon | 3 | Pokémon need 1 fewer round to evolve, and every other evolution goal (money earned, cards played, deck share) drops by 25% of the original |
| PC Box | Uncommon | 3 | +1 hand size |
| Bag Pocket | Uncommon | 3 | +1 consumable slot |
| Poke Flute | Rare | 5 | Negative Pokémon are 50% more likely |
| Shiny Charm | Rare | 5 | Shiny Pokémon are 50% more likely |
| Partner Ribbon | Rare | 3 | +1 copy of every Tag you are given; like Double Tag, it never copies a Double Tag or a tag Double Tag made |
| HM Case | Rare | 3 | Lifts the ban on your least played banned hand for the rest of the game |
| Day Care | Rare | 3 | Every region clear keeps 1 extra Joker |
| Ball Belt | Rare | 3 | +1 Joker slot |
| GS Ball | Very rare | 1 | Legendary Pokémon can appear in the shop (0.3% per shop Joker) |

Commons share 80% of the draw, uncommons 10%, rares 9%, and GS Ball 1%.

Half of the common draw is a **Hidden Power** voucher while any remain. Each type has one, and each can be redeemed once per run:

| Hidden Power | Effect |
|---|---|
| Normal | Lucky cards: 1 in 3 for +20 Mult (was 1 in 5), 1 in 6 for $20 (was 1 in 15) |
| Fire | Mult cards give +10 Mult (was +4) |
| Water | Bonus cards give +100 Chips (was +30) |
| Electric | Gold cards give $7 (was $3) |
| Grass | Seeds pay $25 on blooming (was $15); Flower cards give X3 Mult (was X2) |
| Ice | Glass cards give X3 Mult (was X2) and break 1 in 6 (was 1 in 4) |
| Fighting | Familiar, Grim, Incantation and Cryptid make 1 more card; Aura, Talisman, Deja Vu, Trance and Medium take 1 more card; Immolate pays $40 (was $20); Ectoplasm and Ouija cost 1 less hand size; Ankh and Hex no longer destroy your other Jokers (Ankh needs a free Joker slot); Wraith no longer sets money to $0 |
| Poison | Hazard cards are destroyed 1 in 8 (was 1 in 3) |
| Ground | Planet cards, and Black Hole, level hands 50% more |
| Flying | Foil gives X1.5 Chips (was +50 Chips) |
| Psychic | Polychrome gives X2 Mult (was X1.5) |
| Bug | Holographic gives +50 Mult (was +10) |
| Rock | Stone cards give X1.5 Chips (was +50 Chips) |
| Ghost | Tarot cards that select cards select 1 more; The Emperor and The High Priestess create 3 cards (was 2); The Fool creates 2 copies; Judgement rolls 40% Common, 35% Uncommon, 25% Rare (was 70/25/5); The Hermit caps at $40 (was $20) and Temperance at $100 (was $50); Wheel of Fortune hits 1 in 3 (was 1 in 4) |
| Dragon | Each Shiny card adds 2 Booster Pack slots (was 1) |
| Dark | Shop playing cards are Negative 1 in 30; copies of a Negative playing card lose Negative |
| Steel | Steel cards give X2 Mult (was X1.5) |
| Fairy | Wild cards count as every suit for suit requirements (Flower cards, Flower Pot) and are immune to every debuff except permanent ones |
| Bird | Only offered while MissingNo. is in your Joker slots. "Buy at your own risk?" Every edition becomes **Glitched**, now and for the rest of the run: other edition effects (Negative's slot and Shiny's pack included) are replaced, and each Glitched card's values are scrambled between X0.1 and X10, rerolled every hand played or discarded. Counters (Energy, evolution rounds, levels, slots) are left alone |

### Nuzlocke Mode

Turn it on in the mod's settings (**Mods → Gym Challenge → Config**). It applies to League runs started afterwards, and a run keeps the mode it began with.

Gym Leaders draw from 30 more statuses, and no status repeats within a region. Each Leader's status matches their type or signature move: Brock and Roxanne use Rock Tomb, Norman's Slaking loafs with Truant, and Leon Gigantamaxes.

| Status | From | Effect |
|---|---|---|
| Sunny Day | All in Jest: The Day | Hand must contain a Heart or Diamond |
| Rain Dance | All in Jest: The Dagger | Hand must contain a Spade or Club |
| Torment | All in Jest: The Elk | Cannot play the same poker hand twice in a row |
| Taunt | All in Jest: The God | Every played card must score |
| Embargo | All in Jest: The Silence | Scored cards cannot be retriggered |
| Haze | All in Jest: Rubber Duck | Poker hands score as level 1 |
| Mean Look | All in Jest: The Dragon | No cards are drawn until your hand is empty |
| Perish Song | All in Jest: The Horror | Final hand makes a random Joker Perishable |
| Gravity | Cryptid: Nostalgic Arm | Must play 4 or fewer cards |
| Trick | Cryptid: The Trick | After each hand, cards held in hand flip face down |
| Trick Room | Cryptid: Lemon Trophy | Mult cannot exceed Chips |
| Sand Attack | Cryptid: Turquoise Tornado | 1 in 4 chance a hand misses and scores nothing |
| Stealth Rock | All in Jest: The Field | All cards are debuffed until 5 cards are discarded (or discards run out) |
| Sticky Web | All in Jest: The Manacle | -1 hand size after each hand played |
| Leech Seed | All in Jest: The Groan | Blind starts at 1X and grows +1X after each hand |
| Iron Defense | All in Jest: The Thorn | All Enhanced cards are debuffed |
| Outrage | All in Jest: The Arrow | Each hand must outscore the last |
| Whirlwind | All in Jest: The Bird | Jokers are shuffled before each hand scores |
| Frostbite | All in Jest: The Steed | Playing a hand debuffs all cards held in hand |
| Bind | All in Jest: The Neck | Discard only 1 card at a time |
| Counter | All in Jest: The Hoard | Excess score from this Ante's Blinds is added, up to X1 |
| Truant | All in Jest: The Moon | Every 2nd hand is debuffed |
| Imprison | The Eye | No repeat poker hands this round |
| Encore | The Mouth | Play only 1 poker hand type this round |
| Spite | The Pillar | Cards played this Ante are debuffed |
| Smokescreen | The Fish | Cards drawn face down after each hand played |
| Rock Tomb | The Serpent | After Play or Discard, draw at most 3 cards |
| Curse | Verdant Leaf | All cards are debuffed until 1 Joker is sold |
| Gigantamax | Violet Vessel | Massive Blind |
| Double Team | Amber Acorn | Flips and shuffles all Joker cards |

## Testing and feedback

Please report bugs and balance notes through [GitHub Issues](https://github.com/plaxerx/PokermonGymChallenge/issues). For a crash, include the crash text, your stake, your region and ante, and the latest log from `%APPDATA%/Balatro/Mods/lovely/log/`.

The New Game+ systems are the newest and least tested part of this build. Feedback on Crowd, Fog, Obedience, the deck reset and how the challenges stack on Master Ball is especially useful.

## Credits

Made by [plaxerx](https://github.com/plaxerx), with development assistance from
[Claude](https://claude.ai).

Built on [Pokermon](https://github.com/InertSteak/Pokermon) by InertSteak, which supplies the Jokers, types and energy system.

Several Nuzlocke Mode statuses adapt boss blind ideas from [All in Jest](https://github.com/survovoaneend/All-In-Jest) and [Cryptid](https://github.com/SpectralPack/Cryptid), and Hidden Power - Bird adapts Cryptid's Glitched edition. The code here is written fresh.

Balatro is by LocalThunk. Pokémon is owned by Nintendo, Game Freak and The Pokémon Company. This mod is unofficial and not affiliated with any of them.
