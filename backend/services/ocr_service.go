package services

import (
	"bytes"
	"encoding/json"
	"fmt"
	"io"
	"mime/multipart"
	"net/http"
	"os"
	"regexp"
	"strings"
	"time"
)

// OCRProvider defines the interface for different OCR implementations
type OCRProvider interface {
	ExtractText(imagePath string) (string, error)
}

// GoogleVisionProvider implements OCRProvider using Google Cloud Vision API
type GoogleVisionProvider struct {
	APIKey string
}

func (p *GoogleVisionProvider) ExtractText(imagePath string) (string, error) {
	if p.APIKey == "" {
		return "", fmt.Errorf("Google Vision API Key not configured")
	}

	// Read image file
	imageFileData, err := os.ReadFile(imagePath)
	if err != nil {
		return "", err
	}

	// This is a simplified call to Vision API (OCR part only)
	// In a real production app, use the official "google.golang.org/api/vision/v1" package
	// But for this demo, we'll use a direct HTTP request to show the logic

	// Prepare request body
	requestBody := map[string]interface{}{
		"requests": []interface{}{
			map[string]interface{}{
				"image": map[string]interface{}{
					"content": imageFileData,
				},
				"features": []interface{}{
					map[string]interface{}{
						"type": "TEXT_DETECTION",
					},
					map[string]interface{}{
						"type": "WEB_DETECTION",
					},
				},
			},
		},
	}

	jsonData, _ := json.Marshal(requestBody)
	url := fmt.Sprintf("https://vision.googleapis.com/v1/images:annotate?key=%s", p.APIKey)

	resp, err := http.Post(url, "application/json", bytes.NewBuffer(jsonData))
	if err != nil {
		return "", err
	}
	defer resp.Body.Close()

	body, _ := io.ReadAll(resp.Body)
	if resp.StatusCode != http.StatusOK {
		return "", fmt.Errorf("Vision API error: %s", string(body))
	}

	// Simplified parsing of Vision API response
	var result struct {
		Responses []struct {
			FullTextAnnotation struct {
				Text string `json:"text"`
			} `json:"fullTextAnnotation"`
			WebDetection struct {
				FullMatchingImages      []interface{} `json:"fullMatchingImages"`
				PagesWithMatchingImages []interface{} `json:"pagesWithMatchingImages"`
			} `json:"webDetection"`
		} `json:"responses"`
	}

	if err := json.Unmarshal(body, &result); err != nil {
		return "", err
	}

	if len(result.Responses) > 0 {
		resp := result.Responses[0]

		// Check for Web Matching
		if len(resp.WebDetection.FullMatchingImages) > 0 || len(resp.WebDetection.PagesWithMatchingImages) > 0 {
			return "", fmt.Errorf("FRAUD_DETECTED: Gambar ini ditemukan di internet. Harap unggah foto KTP asli.")
		}

		return resp.FullTextAnnotation.Text, nil
	}

	return "", fmt.Errorf("No text detected")
}

// OCRSpaceProvider (Alternative Free API)
type OCRSpaceProvider struct {
	APIKey string
}

func (p *OCRSpaceProvider) ExtractText(imagePath string) (string, error) {
	if p.APIKey == "" {
		p.APIKey = "helloworld" // Default free key (limited)
	}

	file, err := os.Open(imagePath)
	if err != nil {
		return "", err
	}
	defer file.Close()

	body := &bytes.Buffer{}
	writer := multipart.NewWriter(body)
	part, err := writer.CreateFormFile("file", imagePath)
	if err != nil {
		return "", err
	}
	io.Copy(part, file)
	writer.WriteField("apikey", p.APIKey)
	writer.WriteField("language", "eng") // English is more stable and works for NIK digits
	writer.Close()

	req, _ := http.NewRequest("POST", "https://api.ocr.space/parse/image", body)
	req.Header.Set("Content-Type", writer.FormDataContentType())

	client := &http.Client{
		Timeout: 30 * time.Second,
	}
	resp, err := client.Do(req)
	if err != nil {
		return "", err
	}
	defer resp.Body.Close()

	respBody, err := io.ReadAll(resp.Body)
	if err != nil {
		return "", fmt.Errorf("failed to read OCR response: %w", err)
	}

	// Debug logging
	if os.Getenv("DEBUG") == "true" || true { // Force log for now to help user
		fmt.Printf("📥 [OCR.space] Raw Response: %s\n", string(respBody))
	}

	var result struct {
		ParsedResults []struct {
			ParsedText string `json:"ParsedText"`
		} `json:"ParsedResults"`
		OCRExitCode  int      `json:"OCRExitCode"`
		ErrorMessage []string `json:"ErrorMessage"`
		ErrorDetails string   `json:"ErrorDetails"`
	}

	if err := json.Unmarshal(respBody, &result); err != nil {
		// If unmarshal fails, it might be a plain text error
		return "", fmt.Errorf("OCR API returned invalid JSON: %s (Original error: %w)", string(respBody), err)
	}

	if len(result.ParsedResults) > 0 {
		return result.ParsedResults[0].ParsedText, nil
	}

	if len(result.ErrorMessage) > 0 {
		return "", fmt.Errorf("OCR Error: %s %s", result.ErrorMessage[0], result.ErrorDetails)
	}

	return "", fmt.Errorf("OCR failed with exit code %d", result.OCRExitCode)
}

// MockProvider for development
type MockProvider struct{}

func (p *MockProvider) ExtractText(imagePath string) (string, error) {
	// SMART MOCK: Jika nama file tidak mengandung 'ktp' atau 'id', anggap gagal baca NIK
	lowerPath := strings.ToLower(imagePath)
	if !strings.Contains(lowerPath, "ktp") && !strings.Contains(lowerPath, "id") {
		return "GAMBAR BIASA TANPA DATA IDENTITAS", nil
	}

	// Generate a dynamic NIK based on current time to avoid 409 Duplicate Entry errors in DB
	timestamp := time.Now().UnixNano() % 1000000
	mockNIK := fmt.Sprintf("32012345%08d", timestamp)

	// Returns a text that contains a valid 16-digit NIK for testing
	return fmt.Sprintf("PROVINSI JAWA BARAT NIK: %s NAMA: USER MOCK", mockNIK), nil
}

// KTPScanner handles the high-level logic of extracting KTP data
type KTPScanner struct {
	Provider OCRProvider
}

// ScanKTP performs a simplified OCR and NIK extraction process
func (s *KTPScanner) ScanKTP(imagePath string) (string, error) {
	if s.Provider == nil {
		return "", fmt.Errorf("OCR provider not initialized")
	}

	text, err := s.Provider.ExtractText(imagePath)
	if err != nil {
		return "", err
	}

	// 1. NIK Extraction (simplified: just look for 16 digits)
	nik, found := s.ExtractNIK(text)
	if !found {
		return "", fmt.Errorf("Gambar tidak valid KTP, tidak ada NIK. Pastikan foto KTP jelas.")
	}

	return nik, nil
}

// ExtractNIK finds the 16-digit NIK pattern in the text
func (s *KTPScanner) ExtractNIK(text string) (string, bool) {
	// Remove all non-numeric for search
	re := regexp.MustCompile(`\d{16}`)
	match := re.FindString(text)
	if match == "" {
		// Try to fix common OCR errors (O -> 0, I -> 1, L -> 1)
		fixed := text
		fixed = regexp.MustCompile(`[OI]`).ReplaceAllString(fixed, "0")
		fixed = regexp.MustCompile(`[ILl]`).ReplaceAllString(fixed, "1")
		match = re.FindString(fixed)
	}

	if match != "" {
		// Sharp Validation
		if s.ValidateNIK(match) {
			return match, true
		}
	}
	return "", false
}

// ValidateNIK performs basic validation of Indonesian NIK (length only)
func (s *KTPScanner) ValidateNIK(nik string) bool {
	return len(nik) == 16
}

// NewKTPScanner creates a scanner based on env config
func NewKTPScanner() *KTPScanner {
	if os.Getenv("MOCK_OCR") == "true" {
		return &KTPScanner{Provider: &MockProvider{}}
	}

	visionKey := os.Getenv("GOOGLE_VISION_API_KEY")
	if visionKey != "" {
		return &KTPScanner{Provider: &GoogleVisionProvider{APIKey: visionKey}}
	}

	// Fallback to OCR.space (free)
	ocrSpaceKey := os.Getenv("OCR_SPACE_API_KEY")
	return &KTPScanner{Provider: &OCRSpaceProvider{APIKey: ocrSpaceKey}}
}
