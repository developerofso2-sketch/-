// Easter-egg registry. Every secret has a place, a trigger and a reason to exist (see docs/EASTER_EGGS.md).
export interface EggDef { id: string; chapter: number; where: string; how: string; why: string }
export const eggs: EggDef[] = [
  { id: 'numbers_station', chapter: 1, where: 'hotel_room radio', how: 'use the radio 3 times', why: 'Someone is counting 6-7 to Hale: the case number is older than the case.' },
  { id: 'empty_lift', chapter: 1, where: 'hotel_lobby lift', how: 'call the broken lift 3 times', why: 'Wet footprints of someone who just left: the double is always one step ahead.' },
  { id: 'jukebox', chapter: 1, where: 'hotel_lobby jukebox', how: 'play it', why: '"Song for no one" — the game title of the hero’s identity; switches music to calm.' },
  { id: 'pixel_detective', chapter: 1, where: 'kettle_st kiosk', how: 'examine the kiosk twice', why: 'Parody of the medium itself: a detective made of squares.' },
  { id: 'dial67', chapter: 2, where: 'kettle_st phone booth', how: 'dial 6-7 from chapter 2', why: 'Hale hears his own recorded voice: setup for the tape in chapter 4.' },
  { id: 'report_typed', chapter: 1, where: 'precinct typewriter', how: 'use it', why: '"Detectives: one" typed twice — the count is wrong.' },
  { id: 'six_seven', chapter: 3, where: 'foundry_ln graffiti', how: 'examine', why: 'Nod to the internet "6 7" meme: kids repeat it and swear it means nothing.' },
  { id: 'pigeon', chapter: 2, where: 'Ledger classifieds (e_ledger2)', how: 'read page 2', why: 'An absurd classified ad — a pigeon detective seeking a partner: the city laughs at its own fear.' },
  { id: 'coin', chapter: 3, where: 'railyard rail', how: 'put a coin on the rail before the train', why: 'A flattened coin with two faces worn into one.' },
  { id: 'duck', chapter: 4, where: 'archive_basement', how: 'examine the rubber duck', why: 'Programmers’ rubber-duck debugging: Hale explains the case to a duck and hears the gap.' },
  { id: 'case1', chapter: 4, where: 'archive_hall card catalogue', how: 'read card No. 1', why: 'The very first case in the archive: a stolen bicycle, solved — the only clean ending in Greywood.' },
  { id: 'late_reflection', chapter: 5, where: 'hospital mirror', how: 'look 3 times', why: 'The reflection moves a beat late: pays off in the mirror scene.' },
  { id: 'two_cups_ending', chapter: 8, where: 'office67 table', how: 'drink from the clean cup', why: 'The second cup was always for Hale.' },
  { id: 'konami', chapter: 0, where: 'title screen', how: '↑↑↓↓←→←→BA', why: 'A stamp “NOT THAT HALE” appears on the title.' },
]
