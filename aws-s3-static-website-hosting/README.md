# AWS S3 Static Website Hosting with CloudFront

## Project Overview
This project demonstrates how to host a static website using Amazon S3 and deliver it globally through Amazon CloudFront.

The S3 bucket is kept private, while CloudFront securely accesses website files using Origin Access Control (OAC).

## AWS Services Used
- Amazon S3
- Amazon CloudFront
- Origin Access Control (OAC)

## Architecture

Visitor → CloudFront (HTTPS) → OAC → Private S3 Bucket

## Implementation

1. Created an S3 bucket.
2. Enabled static website hosting.
3. Created website files using HTML and CSS.
4. Uploaded website files to S3.
5. Created a CloudFront distribution.
6. Configured OAC to securely access the S3 origin.
7. Restricted public access to the S3 bucket.
8. Configured HTTPS redirection.
9. Configured CloudFront caching.
10. Tested cache behavior and performed cache invalidation.
11. Configured custom 403 and 404 error responses.

## Security
- S3 Block Public Access enabled.
- Direct anonymous access to S3 objects blocked.
- CloudFront authorized through a bucket policy.
- HTTPS enabled for website visitors.

## Testing
- CloudFront homepage successfully loaded over HTTPS.
- Direct S3 object access returned Access Denied.
- CloudFront cache HIT verified.
- Cache invalidation tested.
- Custom 404 error page successfully displayed.

## Project Files
- `index.html` — Main website page.
- `style.css` — Website styling.
- `error.html` — Custom error page.

## Key Learnings
- Static website hosting with S3.
- Content delivery using CloudFront.
- Private S3 origins and OAC.
- Bucket policies and access control.
- HTTPS redirection.
- Caching, cache HITs and invalidation.
- Custom error responses.

## Status
Core implementation and functional testing completed.
