import http from 'k6/http';
import { check, sleep } from 'k6';

// Gunakan environment variable untuk memilih tipe tes. Default adalah load test.
// Cara pakai stress test: k6 run -e TYPE=stress script.js
const isStress = __ENV.TYPE === 'stress';

export const options = {
    stages: isStress ? [
        { duration: '30s', target: 500 },
        { duration: '30s', target: 1000 },
        { duration: '30s', target: 2000 },
        { duration: '30s', target: 5000 },
        { duration: '30s', target: 25000 },
        { duration: '30s', target: 0 },
    ] : [
        { duration: '10s', target: 10 },
        { duration: '30s', target: 50 },
        { duration: '30s', target: 100 },
        { duration: '10s', target: 0 },
    ],
};

export function setup() {
    const url = 'http://localhost:8080/api/v1/users/login';
    const payload = JSON.stringify({
        username: 'admin3@gmail.com',
        password: 'admin3@gmail.com',
    });
    const params = { headers: { 'Content-Type': 'application/json' } };
    const res = http.post(url, payload, params);
    
    let token = '';
    if (res.status === 200) {
        token = res.json().token;
    }
    return { token };
}

export default function (data) {
    const params = {
        headers: {
            Authorization: `Bearer ${data.token}`,
            'Content-Type': 'application/json',
        },
    };

    const url = 'http://localhost:8080/api/v1/categories/1'; // Asumsi ID 1 ada
    const payload = JSON.stringify({ credit_per_kg: 150 });
    const res = http.put(url, payload, params);
    check(res, { 'status is 200 atau 404': (r) => r.status === 200 || r.status === 404 });

    sleep(1);
}
