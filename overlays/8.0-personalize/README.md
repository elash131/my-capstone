# Stage 8.0: Personalize the web UI

Extend the [NetworkPolicy layer](../7.0-netpol/README.md) by personalizing
the Todo List web UI without rebuilding its image.

Add ConfigMaps and a web UI Deployment patch that:

- provide a user name or other displayed text through configuration;
- store a title image as binary ConfigMap data; and
- mount that image read-only in the web UI container.

Name the image ConfigMap `title-image-config`, mount it as `png-storage` at
`/opt/images`, and patch `todolist-nuxt-config` key `NUXT_PUBLIC_USER` with the
selected display name.
