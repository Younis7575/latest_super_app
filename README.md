# Super App

- `younis_super/`: the Flutter app (iOS and Android)
- `backend/`: the Laravel server with the API and the admin panel

Every push to `main` that changes the backend is tested and then goes live at https://superapp.creativeitpark.org
(`.github/workflows/deploy.yml`, explained in `backend/README.md`).
