#!/bin/bash
# This script pulls down and runs the latest container image
# from the Gitlab image repository. Call this in a cronjob.
#
# Prerequisites:
# 1) An authfile with permission to pull the image must 
#    exist at ~/authfiles/site-feasibility-ingest-auth.json 
# 2) The fernet key file must exist at ~/.fernet_key.
#
# Usage: in dev environment, an argument must be supplied with
# the branch name of the container to run. In test and prod,
# no argument is required.

case $HOSTNAME in
    uw2c-dataexe-d)
        ENVIRONMENT="dev"
        TAG="$1"
        ;;
    uw2c-dataexe-t)
        ENVIRONMENT="test"
        TAG="staging"
        ;;
    uw2c-dataexe-p)
        ENVIRONMENT="prod"
        TAG="main"
        ;;
    *)
        echo "Unknown hostname: $HOSTNAME"
        exit 1
        ;;
esac

podman run --pull=always \
--rm \
--authfile ~/authfiles/site-feasibility-ingest-auth.json \
--name site-feasibility-ingest \
--network host \
--mount type=bind,source=/home/svc.rsvc@beigenecorp.net/.fernet_key,target=/.fernet_key  \
-v /mnt/usrfiles:/mnt/usrfiles:rw \
--userns=keep-id \
--group-add keep-groups \
gitlab-ea.beigenecorp.net:5050/dsoe_si/site-feasibility-ingestion:$TAG --log=INFO $ENVIRONMENT
