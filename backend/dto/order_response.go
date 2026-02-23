package dto

type OrderResponse struct {
	ID        uint   `json:"id"`
	Animal    string `json:"animal"`
	Quantity  int    `json:"quantity"`
	Status    string `json:"status"`
	CreatedAt string `json:"created_at"`
}
