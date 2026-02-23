package dto

type ChatResponse struct {
	ID        uint   `json:"id"`
	SenderID  uint   `json:"sender_id"`
	Message   string `json:"message"`
	CreatedAt string `json:"created_at"`
}
