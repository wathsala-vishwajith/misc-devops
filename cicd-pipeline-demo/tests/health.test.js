const request = require('supertest');
const app = require('../src/index');

describe('Health Endpoints', () => {
  afterAll((done) => {
    // Close the server after tests
    done();
  });

  describe('GET /health', () => {
    it('should return 200 and health status', async () => {
      const res = await request(app).get('/health');

      expect(res.statusCode).toBe(200);
      expect(res.body).toHaveProperty('status', 'healthy');
      expect(res.body).toHaveProperty('timestamp');
      expect(res.body).toHaveProperty('uptime');
    });
  });

  describe('GET /health/ready', () => {
    it('should return readiness status', async () => {
      const res = await request(app).get('/health/ready');

      expect(res.statusCode).toBe(200);
      expect(res.body).toHaveProperty('status', 'ready');
    });
  });

  describe('GET /health/live', () => {
    it('should return liveness status', async () => {
      const res = await request(app).get('/health/live');

      expect(res.statusCode).toBe(200);
      expect(res.body).toHaveProperty('status', 'alive');
    });
  });
});
