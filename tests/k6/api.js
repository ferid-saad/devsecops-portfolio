// Étapes 240 et 242 : test de charge de l'API, avec des seuils qui font échouer le test
import http from 'k6/http';
import { check, sleep } from 'k6';

const BASE = __ENV.BASE_URL || 'http://localhost';
const params = { headers: { Host: __ENV.API_HOST || 'gitops-staging.portfolio.local' } };

export const options = {
  stages: [
    { duration: '15s', target: 10 },
    { duration: '45s', target: 10 },
    { duration: '10s', target: 0 },
  ],
  thresholds: {
    http_req_failed: ['rate<0.01'], // moins de 1 % d'erreurs
    http_req_duration: ['p(95)<500'], // 95 % des réponses en moins de 500 ms
  },
};

export default function () {
  for (const route of ['health', 'projects', 'skills']) {
    const res = http.get(`${BASE}/api/${route}`, params);
    check(res, { 'statut 200': (r) => r.status === 200 });
  }
  sleep(0.5);
}
