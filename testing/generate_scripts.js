const fs = require('fs');
const path = require('path');

const categoriesDir = path.join(__dirname, 'categories');
const donationsDir = path.join(__dirname, 'donations');

if (!fs.existsSync(categoriesDir)) fs.mkdirSync(categoriesDir, { recursive: true });
if (!fs.existsSync(donationsDir)) fs.mkdirSync(donationsDir, { recursive: true });

const template = (endpointCode) => `import http from 'k6/http';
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
            Authorization: \`Bearer \${data.token}\`,
            'Content-Type': 'application/json',
        },
    };

    ${endpointCode}

    sleep(1);
}
`;

const files = [
  // Categories
  {
    path: path.join(categoriesDir, '1_get_all_categories.js'),
    code: `const url = 'http://localhost:8080/api/v1/categories';
    const res = http.get(url, params);
    check(res, { 'status is 200': (r) => r.status === 200 });`
  },
  {
    path: path.join(categoriesDir, '2_get_category_by_id.js'),
    code: `const url = 'http://localhost:8080/api/v1/categories/1'; // Asumsi ID 1 ada
    const res = http.get(url, params);
    check(res, { 'status is 200 atau 404': (r) => r.status === 200 || r.status === 404 });`
  },
  {
    path: path.join(categoriesDir, '3_post_category.js'),
    code: `const url = 'http://localhost:8080/api/v1/categories';
    const rand = Math.random().toString(36).substring(7);
    const payload = JSON.stringify({ category_name: \`Cat_\${rand}\`, credit_per_kg: 100 });
    const res = http.post(url, payload, params);
    check(res, { 'status is 201': (r) => r.status === 201 });`
  },
  {
    path: path.join(categoriesDir, '4_put_category.js'),
    code: `const url = 'http://localhost:8080/api/v1/categories/1'; // Asumsi ID 1 ada
    const payload = JSON.stringify({ credit_per_kg: 150 });
    const res = http.put(url, payload, params);
    check(res, { 'status is 200 atau 404': (r) => r.status === 200 || r.status === 404 });`
  },
  {
    path: path.join(categoriesDir, '5_delete_category.js'),
    code: `const url = 'http://localhost:8080/api/v1/categories/1'; // Asumsi ID 1
    const res = http.del(url, null, params);
    check(res, { 'status is 200 atau 404': (r) => r.status === 200 || r.status === 404 });`
  },

  // Donations
  {
    path: path.join(donationsDir, '1_get_donations.js'),
    code: `const url = 'http://localhost:8080/api/v1/donations';
    const res = http.get(url, params);
    check(res, { 'status is 200': (r) => r.status === 200 });`
  },
  {
    path: path.join(donationsDir, '2_post_donation.js'),
    code: `const url = 'http://localhost:8080/api/v1/donations';
    const payload = JSON.stringify({
        machine_id: 1,
        products: [{ category_id: 1, weight_kg: 2.5 }]
    });
    const res = http.post(url, payload, params);
    check(res, { 'status is 201 atau 200': (r) => r.status === 201 || r.status === 200 });`
  },
  {
    path: path.join(donationsDir, '3_get_user_products.js'),
    code: `const url = 'http://localhost:8080/api/v1/donations/products/user/1';
    const res = http.get(url, params);
    check(res, { 'status is 200': (r) => r.status === 200 });`
  },
  {
    path: path.join(donationsDir, '4_get_recent_donations.js'),
    code: `const url = 'http://localhost:8080/api/v1/donations/recent';
    const res = http.get(url, params);
    check(res, { 'status is 200': (r) => r.status === 200 });`
  },
  {
    path: path.join(donationsDir, '5_get_all_products.js'),
    code: `const url = 'http://localhost:8080/api/v1/donations/products/';
    const res = http.get(url, params);
    check(res, { 'status is 200': (r) => r.status === 200 });`
  }
];

files.forEach(f => {
  fs.writeFileSync(f.path, template(f.code));
  console.log('Generated:', f.path);
});

console.log('Selesai membuat 10 file pengujian.');
