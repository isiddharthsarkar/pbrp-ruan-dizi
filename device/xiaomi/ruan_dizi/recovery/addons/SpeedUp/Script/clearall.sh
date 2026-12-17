#!/sbin/sh

# Creating a history file in the Download/Speed-Up-by-Siddharth_Sarkar.log directory.
dirs=$(find /data -type d \( -name 'cache' -o -name 'code_cache' -o -name 'dalvik-cache' -o -name 'package_cache' -o -name 'resource-cache' -o -name 'gallery_disk_cache' \))
total_size=0
for dir in $dirs; do
    dir_size=$(du -ms "$dir" | awk '{print $1}')
    total_size=$((total_size + dir_size))
done
echo "[$(date +"%H:%M:%S-%d/%m/%Y")]: Delete "$total_size"MB cache" >> /data/media/0/Download/Speed-Up-by-Siddharth_Sarkar.log


# Clearing entire system cache
rm -rf /cache/*
find /data -type d \( -name 'resource-cache' -o -name 'package_cache' -o -name 'dalvik-cache' -o -name 'code_cache' -o -name 'cache' -o -name 'gallery_disk_cache' \) -exec rm -rf {} +


# Cleaning up directories in two spaces
find /data/media/{0,10} \( -name "com.xiaomi.bluetooth" -o -name "debug_log" -o -name "BugReportCache" -o -name ".deleteRecord" -o -name ".UTSystemConfig" -o -name ".xlDownload" -o -name ".thumbnails" \) -type d -exec rm -rf {} +
find /data/media/{0,10} -type d -empty -delete


# Deleting all backups, keeping only the 3 most recent ones.
ls -dt /data/media/0/SwiftBackup/accounts/*/backups/calls/local/* | tail -n +4 | xargs rm -rf
ls -dt /data/media/0/SwiftBackup/accounts/*/backups/sms/local/* | tail -n +4 | xargs rm -rf
ls -dt /data/media/0/MIUI/backup/AllBackup/*/ | tail -n +4 | xargs rm -rf
