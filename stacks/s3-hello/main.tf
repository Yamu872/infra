# ---- KMS: S3 用のカスタマー管理キー（CMK） ----
resource "aws_kms_key" "s3" {
  description             = "CMK for S3 default encryption"
  deletion_window_in_days = 7
  enable_key_rotation     = true
}

resource "aws_kms_alias" "s3" {
  name          = "alias/s3-default-encryption"
  target_key_id = aws_kms_key.s3.key_id
}

resource "aws_s3_bucket" "this" {
  bucket = "${var.project_name}-${var.bucket_suffix}"
  tags = {
    Project = var.project_name
    Env     = "dev"
    Owner   = "tatsuya"
  }
}

# 1) 所有権をバケットオーナーに統一（ACL無効化の現代標準）
resource "aws_s3_bucket_ownership_controls" "this" {
  bucket = aws_s3_bucket.this.id
  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

# 2) パブリックアクセス全面ブロック（誤公開の事故防止）
resource "aws_s3_bucket_public_access_block" "this" {
  bucket                  = aws_s3_bucket.this.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# 3) バージョニング（上書き・削除への保険）
resource "aws_s3_bucket_versioning" "this" {
  bucket = aws_s3_bucket.this.id
  versioning_configuration {
    status = "Enabled"
  }
}

# 4) 既定のサーバサイド暗号化（まずは簡単なSSE-S3）
resource "aws_s3_bucket_server_side_encryption_configuration" "this" {
  bucket = aws_s3_bucket.this.id
  rule {
    bucket_key_enabled = true # KMSリクエストを抑制してコスト最適化

    apply_server_side_encryption_by_default {
      sse_algorithm     = "aws:kms"
      kms_master_key_id = aws_kms_key.s3.arn
    }
  }
}

# 5) 古い世代を自動整理（ライフサイクル管理）
resource "aws_s3_bucket_lifecycle_configuration" "this" {
  bucket = aws_s3_bucket.this.id
  rule {
    id     = "expire-old-versions"
    status = "Enabled"
    filter {}
    noncurrent_version_expiration {
      noncurrent_days = 30
    }
  }
}

# 追加: 暗号化を KMS のみに強制（SSE-S3や未指定を拒否）
resource "aws_s3_bucket_policy" "force_kms" {
  bucket = aws_s3_bucket.this.id
  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Sid : "DenyUnEncryptedObjectUploads",
        Effect : "Deny",
        Principal : "*",
        Action : "s3:PutObject",
        Resource : "arn:aws:s3:::${aws_s3_bucket.this.bucket}/*",
        Condition : {
          StringNotEquals : {
            "s3:x-amz-server-side-encryption" : "aws:kms"
          }
        }
      },
      {
        Sid : "DenyWrongKMSKey",
        Effect : "Deny",
        Principal : "*",
        Action : "s3:PutObject",
        Resource : "arn:aws:s3:::${aws_s3_bucket.this.bucket}/*",
        Condition : {
          StringNotEquals : {
            "s3:x-amz-server-side-encryption-aws-kms-key-id" : aws_kms_key.s3.arn
          }
        }
      }
    ]
  })
}
