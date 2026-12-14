#if DEBUG
/// A short game as Live exports it, already stored without names, for
/// previews and `-DeckmasterSampleData YES`.
enum SampleLiveLog {
    static let text = """
    Setup
    [opponent] chose heads for the opening coin flip.
    [opponent] won the coin toss.
    [opponent] decided to go first.
    [opponent] drew 7 cards for the opening hand.
    - 7 drawn cards.
    [you] drew 7 cards for the opening hand.
    - 7 drawn cards.
       • Mega Kangaskhan ex, Basic Grass Energy, Lillie's Pearl, Teal Mask Ogerpon ex, Boss's Orders, Latias ex, Mega Kangaskhan ex
    [opponent] played Dunsparce to the Active Spot.
    [you] played Mega Kangaskhan ex to the Active Spot.
    [you] played Teal Mask Ogerpon ex to the Bench.

    [opponent]'s Turn
    [opponent] drew a card.
    [opponent] played Battle Cage to the Stadium spot.
    [opponent] attached Lucky Helmet to Dunsparce in the Active Spot.
    [opponent] ended their turn.

    [you]'s Turn
    [you] drew Prism Energy.
    [you]'s Mega Kangaskhan ex used Run Errand.
    - [you] drew 2 cards.
       • Night Stretcher, Energy Switch
    [you]'s Teal Mask Ogerpon ex used Teal Dance.
    - [you] attached Basic Grass Energy to Teal Mask Ogerpon ex on the Bench.
    - [you] drew Basic Water Energy.
    [you] attached Prism Energy to Teal Mask Ogerpon ex on the Bench.
    [you] ended their turn.

    [opponent]'s Turn
    [opponent] drew a card.
    [opponent] played Dawn.
    - [opponent] drew 3 cards.
       • Abra, Kadabra, Alakazam
    - [opponent] shuffled their deck.
    [opponent] played Abra to the Bench.
    [opponent] evolved Dunsparce to Dudunsparce in the Active Spot.
    [opponent]'s Abra is now in the Active Spot.
    [opponent]'s Abra used Teleportation Attack on [you]'s Mega Kangaskhan ex for 10 damage.

    [you]'s Turn
    [you] drew Basic Grass Energy.
    [you] retreated Mega Kangaskhan ex to the Bench.
    [you]'s Teal Mask Ogerpon ex is now in the Active Spot.
    [you]'s Teal Mask Ogerpon ex used Myriad Leaf Shower on [opponent]'s Abra for 120 damage.
    - Damage breakdown:
       • Base damage: 30 damage
       • 3 attached Energy: 90 damage
       • Total damage: 120 damage

    [opponent]'s Abra was Knocked Out!
    [you] took a Prize card.
    Meowth ex was added to [you]'s hand.
    [opponent]'s Dudunsparce is now in the Active Spot.
    Opponent conceded. [you] wins.
    """
}
#endif
