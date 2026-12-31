extends Resource

class_name SongData

# the information for the songs for level select
@export var title: String
@export var artist: String
@export var audio: AudioStream
@export var chart: Animation
@export var animation_name: String
@export var cover_image: Texture2D

# variables for grouping kana for different bpm songs
@export var group_gap: float = 1.0
@export var next_count: int = 3
