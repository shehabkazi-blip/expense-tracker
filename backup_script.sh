#!/bin/bash

# ভেরিয়েবল সেটআপ
DATE=$(date +%Y-%m-%d_%H-%M-%S)
BACKUP_DIR="./backups"
DB_NAME="expense_tracker"
S3_BUCKET="expense-tracker-shehab1"

# ব্যাকআপ ডিরেক্টরি তৈরি করুন
mkdir -p $BACKUP_DIR

# MongoDB ডাম্প নেওয়া (কনটেইনারের ভেতর থেকে)
# নোট: এটি লোকাল পিসিতে তখনই কাজ করবে যদি কনটেইনার রানিং থাকে
docker exec expense-mongo mongodump --db=$DB_NAME --archive=/tmp/backup.archive
docker cp expense-mongo:/tmp/backup.archive $BACKUP_DIR/backup-$DATE.archive

# S3-তে আপলোড করা
aws s3 cp $BACKUP_DIR/backup-$DATE.archive s3://$S3_BUCKET/backups/

# পুরোনো ব্যাকআপ লোকাল থেকে ডিলিট করা
rm $BACKUP_DIR/backup-$DATE.archive

echo "Backup uploaded successfully at $DATE"
