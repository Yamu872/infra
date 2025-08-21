variable "aws_region" {
  type        = string
  description = "デプロイ先リージョン"
  default     = "ap-northeast-1"
}

variable "aws_profile" {
  type        = string
  description = "~/.aws/credentials のプロファイル名"
  default     = "ty-yamamoto"   
}

variable "state_bucket_name" {
  type        = string
  description = "Terraform state を保存する S3 バケット名（グローバル一意）"
}

variable "lock_table_name" {
  type        = string
  description = "Terraform ロック用 DynamoDB テーブル名"
  default     = "tf-locks"
}