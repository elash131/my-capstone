# Stage 8.1: Scheduled database backups

Extend the [Personalization layer](../8.0-personalize/README.md) with scheduled
MariaDB backups.

Add a `mariadb-backup-pvc` PersistentVolumeClaim (`ReadWriteOnce`, 2 Gi) and a
`mariadb-backup` CronJob that:

- runs once a day at 02:00, never runs two backups at the same time
  (`concurrencyPolicy: Forbid`), and keeps the last 3 successful and the last
  failed Job;
- uses the `mariadb` image to run `mariadb-dump` against the `backend` Service,
  writing `/backup/<YYYYMMDD-HHMM>/<database>.sql`;
- reads the root password from `todolist-db-secret` key `MYSQL_ROOT_PASSWORD` and
  the database name from `todolist-config` key `MYSQL_DB`;
- mounts `mariadb-backup-pvc` at `/backup`.

Add a `mariadb-backup-validation` Pod (image `ghcr.io/bennyro-mta/toolbox`, which keeps running on its own) that mounts
`mariadb-backup-pvc` read-only at `/backup`, so you can list the dumps:

```bash
kubectl apply -k .
kubectl get cronjob,jobs -n todolist
kubectl create job manual-backup --from=cronjob/mariadb-backup -n todolist   # don't wait until 02:00
kubectl exec -n todolist mariadb-backup-validation -- ls -R /backup
```

`mariadb-backup-pvc` is `ReadWriteOnce`: on a multi-node cluster the CronJob's
Pods and the validation Pod must run on the same node as the volume.
