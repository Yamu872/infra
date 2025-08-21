variable "aws_region" {
  description = "デプロイ先リージョン"
  type        = string
  default     = "ap-northeast-1" # 東京
}

variable "aws_profile" {
  description = "~/.aws/credentials のプロファイル名"
  type        = string
  default     = "default"
}

variable "project_name" {
  description = "リソース名の接頭辞"
  type        = string
  default     = "tf-s3-hello"
}

variable "bucket_suffix" {
  description = "S3バケット名の一意化サフィックス（自由な英数字）"
  type        = string
}