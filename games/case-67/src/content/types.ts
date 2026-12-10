// Data model for all game content. Text never lives here: every text is a locale key,
// mostly derived from ids (see docs/ARCHITECTURE.md "Text keys").

export type Dir = 'down' | 'up' | 'left' | 'right'
/** Condition: "flag:x" "!flag:x" "ev:id" "!ev:id" "ded:id" "var:name>=2" "ch>=3" "seen:dlg.node" "room:id" "egg:id" "dec:key=value"; arrays = AND; "any(a|b)" = OR */
export type Cond = string | string[]
/** Effect: "flag:x" "unflag:x" "give:ev" "var:n+=1" "var:n=3" "obj:id" "egg:id" "dec:key=value" "pin:ev" "trust:char+=1" */
export type Effect = string

export type EvCategory = 'physical' | 'document' | 'photo' | 'audio' | 'testimony' | 'personal' | 'archive' | 'secret' | 'contradiction' | 'insight'
export type EvView = 'object' | 'document' | 'photo' | 'audio' | 'testimony' | 'note' | 'newspaper'

export interface PhotoHotspot { id: string; x: number; y: number; r: number; effects?: Effect[] }
export interface EvidenceDef {
  id: string
  category: EvCategory
  chapter: number
  /** Room id where it is obtained */
  source: string
  characters: string[]
  locations: string[]
  events?: string[]
  importance: 'key' | 'support' | 'optional'
  view: EvView
  /** Document / newspaper pages: keys ev.<id>.p1..pN */
  pages?: number
  /** Painter id for photo/object art (src/art/evidenceArt.ts) */
  art?: string
  hotspots?: PhotoHotspot[]
  /** Audio transcript: speakers per line, keys ev.<id>.l1..lN */
  transcript?: string[]
  /** When this condition is true the evidence shows extra text ev.<id>.re (reinterpretation after the twist) */
  reinterpretedBy?: Cond
}

export interface DeductionDef {
  id: string
  chapter: number
  question: string
  /** All pairs must be linked on the board */
  links: [string, string][]
  effects?: Effect[]
  /** Deductions this one disproves (they stay on the board as refuted versions) */
  refutes?: string[]
  /** A plausible but wrong reading: accepted silently, can be refuted later */
  wrong?: boolean
}
export interface QuestionDef { id: string; chapter: number; required: boolean }
/** Comparing two pieces of evidence in the journal */
export interface ComparisonDef { a: string; b: string; effects: Effect[]; key: string }

export interface CharacterDef {
  id: string
  age: number | null
  sprite: CharSprite
  portrait: PortraitSpec
  voice: { pitch: number; rate: number; wave: OscillatorType }
  /** Bio entries keys char.<id>.bio<i>, shown when cond passes */
  bios: Cond[]
}
export interface CharSprite {
  coat: string; coat2?: string; pants: string; skin: string; hair: string
  hat?: 'fedora' | 'cap' | 'none' | 'nurse' | 'scarf'
  build?: 'slim' | 'wide' | 'old' | 'small'
  skirt?: boolean; glasses?: boolean; beard?: boolean; faceHidden?: boolean
}
export interface PortraitSpec { skin: string; hair: string; coat: string; hairStyle: 'short' | 'bald' | 'long' | 'bun' | 'grey' | 'curly'; hat?: 'fedora' | 'cap' | 'none'; glasses?: boolean; beard?: boolean; mustache?: boolean; faceHidden?: boolean; scarf?: boolean }

export type FloorStyle = 'wood' | 'tile' | 'carpet' | 'concrete' | 'asphalt' | 'sidewalk' | 'linoleum' | 'cobble' | 'dirt' | 'grass' | 'rails' | 'water' | 'checker' | 'gravel'
export type WallStyle = 'wallpaper' | 'brick' | 'plaster' | 'concrete' | 'panel' | 'tileWall' | 'metal' | 'stone' | 'fence'

export interface InteractDef {
  id: string
  verb: 'examine' | 'take' | 'read' | 'listen' | 'talk' | 'use' | 'open' | 'enter' | 'call'
  cond?: Cond
  /** Steps run on use; default: a thought note int.<id> */
  steps?: Step[]
  /** Disappears after first use (taken items) */
  once?: boolean
  /** Hotspot override in tiles relative to prop origin */
  area?: { x: number; y: number; w: number; h: number }
}
export interface PropPlacement {
  kind: string
  x: number
  y: number
  id?: string
  cond?: Cond
  flip?: boolean
  solid?: boolean
  interact?: InteractDef
  /** Light this prop emits (lamps, windows) */
  light?: LightDef
  tint?: string
}
export interface LightDef { x?: number; y?: number; r: number; color: string; intensity?: number; flicker?: number; id?: string; cond?: Cond; cone?: Dir }
export interface NpcPlacement { id: string; x: number; y: number; dir?: Dir; cond?: Cond; dialogue: string; idle?: 'still' | 'smoke' | 'read' | 'pace' | 'sit' | 'work' }
export interface TriggerDef { id: string; x: number; y: number; w: number; h: number; cond?: Cond; once?: boolean; steps: Step[] }
export interface ExitDef { x: number; y: number; w: number; h: number; to: string; spawn: string; cond?: Cond; lockedNote?: string }

export interface RoomDef {
  id: string
  tiles: string[]
  floor: FloorStyle
  floor2?: FloorStyle
  floor3?: FloorStyle
  wall: WallStyle
  wallColor?: string
  outdoor?: boolean
  dark: number
  tint?: string
  weather?: 'rain' | 'drizzle' | 'fog' | 'snow' | 'none'
  ambience: string
  music?: string
  flashlight?: boolean
  dust?: boolean
  props: PropPlacement[]
  lights?: LightDef[]
  exits?: ExitDef[]
  spawns: Record<string, [number, number, Dir]>
  npcs?: NpcPlacement[]
  triggers?: TriggerDef[]
  /** Script run on every entry (after transition) */
  onEnter?: Step[]
}

export interface DialogueNode {
  /** Speakers of consecutive lines: keys dlg.<d>.<node>.<i> */
  who: string[]
  next?: string
  choices?: ChoiceDef[]
  effects?: Effect[]
  /** run a script after the node (e.g. cutscene beat) */
  steps?: Step[]
}
export interface ChoiceDef {
  next: string | null
  cond?: Cond
  effects?: Effect[]
  once?: boolean
  /** "ask" choices are kept when revisiting; "leave" ends */
  kind?: 'ask' | 'say' | 'leave' | 'accuse'
}
export interface DialogueDef {
  id: string
  /** First matching entry wins */
  start: { cond?: Cond; node: string }[]
  nodes: Record<string, DialogueNode>
  /** Presenting evidence: evidence id -> node */
  asks?: Record<string, string>
  askDefault?: string
}

export type Step =
  | ['note', string]
  | ['say', string, string]
  | ['dialogue', string]
  | ['give', string]
  | ['effects', ...Effect[]]
  | ['wait', number]
  | ['fade', 'in' | 'out', number?]
  | ['go', string, string]
  | ['move', string, number, number, number?]
  | ['face', string, ...Dir[]]
  | ['anim', string, string]
  | ['cam', 'pan', number, number, number] | ['cam', 'zoom', number, number] | ['cam', 'follow'] | ['cam', 'shot', string]
  | ['letterbox', boolean]
  | ['sfx', string]
  | ['music', string]
  | ['ambience', string]
  | ['title', string]
  | ['card', string]
  | ['doc', string]
  | ['if', Cond, StepArray, StepArray?]
  | ['objective', string | null]
  | ['chapterEnd', number]
  | ['npc', string, 'show' | 'hide']
  | ['light', string, boolean]
  | ['scene', string]
  | ['ending', string]
  | ['credits']
  | ['autosave']
  | ['toast', string]
  | ['choose', string, ...[string, StepArray][]]
export interface StepArray extends Array<Step> {}

export interface ObjectiveDef { id: string; doneWhen: Cond }
export interface ChapterDef {
  n: number
  /** Room and spawn where the chapter starts */
  room: string
  spawn: string
  intro: Step[]
  objectives: ObjectiveDef[]
}
