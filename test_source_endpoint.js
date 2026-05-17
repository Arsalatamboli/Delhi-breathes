/**
 * Quick test script for source identification endpoint
 * Run: node test_source_endpoint.js
 */

const http = require('http');

const testEndpoint = () => {
  return new Promise((resolve, reject) => {
    const options = {
      hostname: 'localhost',
      port: 5000,
      path: '/api/source-identification?lat=28.6139&lng=77.2090',
      method: 'GET',
      headers: {
        'Content-Type': 'application/json'
      }
    };

    const req = http.request(options, (res) => {
      let data = '';

      res.on('data', (chunk) => {
        data += chunk;
      });

      res.on('end', () => {
        try {
          const json = JSON.parse(data);
          resolve({ status: res.statusCode, data: json });
        } catch (error) {
          reject(new Error(`Failed to parse JSON: ${error.message}`));
        }
      });
    });

    req.on('error', (error) => {
      reject(error);
    });

    req.setTimeout(30000, () => {
      req.destroy();
      reject(new Error('Request timeout'));
    });

    req.end();
  });
};

// Run test
testEndpoint()
  .then((result) => {
    console.log('\n=== Source Identification Endpoint Test ===\n');
    console.log(`Status Code: ${result.status}`);
    console.log('\nSample JSON Output:\n');
    console.log(JSON.stringify(result.data, null, 2));
    console.log('\n=== Test Complete ===\n');
  })
  .catch((error) => {
    console.error('\n=== Test Failed ===\n');
    console.error('Error:', error.message);
    console.error('\nNote: Make sure the backend server is running on port 5000');
    console.error('Start server with: cd backend && npm start\n');
  });

