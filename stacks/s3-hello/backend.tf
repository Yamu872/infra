terraform {
  backend "s3" {
    bucket = "tfstate-tatsuya-20250820"
    key    = "tf-s3-hello/terraform.tfstate"
    region = "ap-northeast-1"
    profile = "ty-yamamoto" 
    use_lockfile = true
    encrypt = true
  }
}