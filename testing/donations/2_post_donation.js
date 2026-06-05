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

    const url = 'http://localhost:8080/api/v1/donations';
    const payload = JSON.stringify({
        machine_id: 1,
        products: [{ category_id: 1, weight_kg: 2.5 }]
    });
    const res = http.post(url, payload, params);
    check(res, { 'status is 201 atau 200': (r) => r.status === 201 || r.status === 200 });

    sleep(1);
}
