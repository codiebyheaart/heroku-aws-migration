require('dotenv').config();
const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
const morgan = require('morgan');

const app = express();
const PORT = process.env.PORT || 3000;

// Middleware
app.use(helmet());
app.use(cors());
app.use(morgan('combined'));
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// Routes
app.get('/', (req, res) => {
    res.json({
        message: 'Welcome to Heroku → AWS Migration Demo',
        environment: process.env.NODE_ENV || 'development',
        timestamp: new Date().toISOString(),
        platform: 'AWS EC2',
        version: '1.0.0'
    });
});

app.get('/health', (req, res) => {
    res.status(200).json({
        status: 'healthy',
        uptime: process.uptime(),
        timestamp: new Date().toISOString()
    });
});

app.get('/api/info', (req, res) => {
    res.json({
        app: 'Heroku to AWS Migration Demo',
        description: 'This application demonstrates a successful migration from Heroku PaaS to AWS EC2 infrastructure',
        features: [
            'Dockerized deployment',
            'Nginx reverse proxy',
            'SSL/TLS encryption',
            'CI/CD with GitHub Actions',
            'Cost-optimized infrastructure'
        ],
        migration_benefits: {
            cost_savings: '60-70% compared to Heroku',
            control: 'Full infrastructure control',
            scalability: 'Flexible scaling options',
            customization: 'Custom server configurations'
        }
    });
});

app.get('/api/stats', (req, res) => {
    res.json({
        memory: {
            used: Math.round(process.memoryUsage().heapUsed / 1024 / 1024) + ' MB',
            total: Math.round(process.memoryUsage().heapTotal / 1024 / 1024) + ' MB'
        },
        uptime: Math.round(process.uptime()) + ' seconds',
        node_version: process.version,
        platform: process.platform
    });
});

// 404 handler
app.use((req, res) => {
    res.status(404).json({
        error: 'Route not found',
        path: req.path
    });
});

// Error handler
app.use((err, req, res, next) => {
    console.error(err.stack);
    res.status(500).json({
        error: 'Internal server error',
        message: process.env.NODE_ENV === 'production' ? 'Something went wrong' : err.message
    });
});

// Start server
app.listen(PORT, '0.0.0.0', () => {
    console.log(`✅ Server running on port ${PORT}`);
    console.log(`🌍 Environment: ${process.env.NODE_ENV || 'development'}`);
    console.log(`📊 Health check available at: http://localhost:${PORT}/health`);
});

module.exports = app;
