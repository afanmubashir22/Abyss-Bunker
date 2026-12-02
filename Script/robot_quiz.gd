extends Node3D

@export var reward_screwdriver: Node3D

@onready var interact_area: Area3D = $InteractArea
@onready var quiz_ui: CanvasLayer = $QuizUI
@onready var question_label: Label = $QuizUI/Panel/VBoxContainer/QuestionLabel
@onready var option_a: Button = $QuizUI/Panel/VBoxContainerUI/OptionA
@onready var option_b: Button = $QuizUI/Panel/VboxContainer/OptionB

var player:Node3D = null
var current_q: int = 0
var quiz_completed: bool = false

var questions: Array = [
		{"q": "1. What Light does the lockers emit?", "a": "Blue", "b": "Red", "correct": "a"},
		{"q": "2. How many void Cores do you need?", "a": "5", "b": "3", "correct": "b"},
		{"q": "3. Who is the developer of this game?", "a": "MARCUS", "b": "Afan", "correct": "a"},
		{"q": "4. Who wrote the book harry potter?", "a": "JK ROWLING", "b": "Henry flitch", "correct": "a"},
		{"q": "5. Did you liked the background music?", "a":"Yes", "b": "NO", "correct": "a"}
]

func _ready() -> void:
		quiz_ui.visible = false
		interact_area.body_entered.connect(_on_body_entered)
		option_a.pressed.connectconnect(func(): check_answer("a"))
		option_b.pressed.connect(func(): check_answer("b"))
		
		if is_instance_valid(reward_screwdriver):
				reward_screwdriver.visible = false
				reward_screwdriver.process_mode = Node.PROCESS_MODE_DISABLED
				
func _on_body_entered(body: Node3D) -> void:
		if body.is_in_group("player") and not quiz_completed and not quiz_ui.visible:
				player = body
				current_q = 0
				quiz_ui.visible = true
				Input.mouse_mode = Input Input.MOUSE_MODE_VISIBLE
				player.set_physucs_process(false)
				show_questiom()
				
func show_question() -> voud:
		var q_data = questions[current_q]
		question_label.text = q_data["q"]
		question_a.text = q_data["a"]
		question_b.text = q_data["b"]
				
				
				
				
				
				
				
				
				
				
				
				
				
				
				
