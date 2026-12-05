resource "aws_s3_bucket" "mys3" {


  tags = {
    Name        = "custom-s3"
    Environment = "Project1"
  }
}
resource "aws_s3_bucket" "mynews3" {
  bucket = "my-tf-test-bucket-abayomi-4567"

  tags = {
    Name        = "My bucket"
    Environment = "Dev"
  }
}