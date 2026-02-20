#!/usr/bin/env bash

#if you don't want to chmod +x then bash ./filename.sh
#prevents issues when running your script on another distro where bash is not at the assumed location. For example, #!/bin/bash would fail on Debian if bash was moved to /usr/bin/bash
#bash_strict_mode.md


set -euo pipefail
#-e: Exit when any executed command return non-zero code. 
#-u: Error out in case an undefined variable is substituted. While this is not always an error as a fair deal of correct code can be written while substituting undefined variables, typos or messed up refactorings manifests this way fairly often.
#-o#: Prevents errors in a pipeline from being masked. If any command in a pipeline fails, that return code will be used as the return code of the whole pipeline.


#-------- CONFIG --------
#if just plugged backup drive in, reload /etc/fstab - use #sudo mount -a or double click in nautilus file manager to mount to fstab mount location.

#List of folders to back up (absolute paths recommended)
SOURCES=(
  "/home/userBob/Documents"
  "/home/userBob/Pictures"
  "/home/userBob/Downloads"
  "/home/userBob/Desktop"
  "/home/userBob/Music"
  "/home/userBob/Videos"
  "/home/userBob/.config"
  "/home/userBob/.local"
  "/home/userBob/.ssh"
)

#Backup destination (local disk, external drive, or mounted NAS)
#setup in /etc/fstab or using disk util in gnome to use disk ID, so if it's connected, its the same mount point

#I trust this is in your /etc/fstab but drive ID.
BACKUP_DEST="/media/lawtonr/USB_Backup"

#Location on your backuped mounted device to store the backup and /log/log.log
BACKUPFOLDER="$BACKUP_DEST""/UserDataBackup/UserData"
if [ ! -d $BACKUPFOLDER ]; then
    echo "Creating:""$BACKUPFOLDER"
    mkdir -p $BACKUPFOLDER
fi
echo "Backup using:""$BACKUPFOLDER"

#Log place
LOGFILE="$BACKUP_DEST/UserDataBackup/Backuplog"
if [ ! -d $LOGFILE ]; then
    echo "Creating:""$LOGFILE"
    mkdir -p $LOGFILE
fi
echo "Logfile using dir:""$LOGFILE"

#Log filename
#If first time executed to dest drive, file won't exist yet.  So check if it exists and if it doesn't create a blank version.
LOGFILE="$LOGFILE""/backup.log"
if [ ! -f $LOGFILE ]; then
    touch $LOGFILE
fi

echo "Starting..."

#Display the log output as it's written
tail -f "$LOGFILE" & 
TAIL_PID=$!

#gnome-terminal --profile=FOLLOWTHATLOG -- tail -f $LOGFILE
#-e now deprecated: gnome-terminal -e "bash -c 'echo hello world; sleep 2'"
#instead now use -- "command"
#gnome-terminal --tab --title="test" --command="bash -c 'cd /etc; ls; $SHELL'"
#gnome-terminal --tab --title="test" --command="bash -c 'tail -f $LOGFILE'"

#follow the log
#command tail -f $LOGFILE

#tail -f $LOGFILE

#rsync options - modify these to your requirements
RSYNC_OPTS=(
  -a        #archive mode (recursive, preserve perms, times, symlinks, etc.)
  -v        #verbose
  --delete  #delete files in backup that were deleted from source
  --human-readable
)

#-------- SCRIPT --------
#Check destination location exists
if mount | grep $BACKUP_DEST > /dev/null; then
  echo "===== Backup started: $(date) =====" >> "$LOGFILE"
  for SRC in "${SOURCES[@]}"; do
    if [[ -d "$SRC" ]]; then
      DEST="$BACKUPFOLDER$(dirname "$SRC")"
      mkdir -p "$DEST"
      echo "Backing up $SRC -> $DEST" >> "$LOGFILE"
      rsync "${RSYNC_OPTS[@]}" "$SRC/" "$DEST/$(basename "$SRC")/" >> "$LOGFILE" 2>&1
    else
      echo "WARNING: Source not found: $SRC" >> "$LOGFILE"
    fi
  done
  kill "$TAIL_PID"
  echo "===== Backup finished: $(date) =====" >> "$LOGFILE"
  echo "" >> "$LOGFILE"
  echo "See $LOGFILE for results."
else
    echo "Are you certain that $BACKUP_DEST is mounted?"
fi

