# SonarQube Configuration

This directory contains SonarQube configuration files for code quality analysis.

## Overview

SonarQube provides continuous inspection of code quality, detecting:
- **Bugs**: Code that is demonstrably wrong
- **Vulnerabilities**: Security issues
- **Code Smells**: Maintainability issues
- **Coverage**: Test coverage metrics
- **Duplications**: Code duplication

## Setup

### Option 1: Using Docker Compose

```bash
# Start SonarQube
docker-compose up -d sonarqube

# Access SonarQube
open http://localhost:9000
```

Default credentials:
- Username: `admin`
- Password: `admin` (change on first login)

### Option 2: Standalone Installation

```bash
# Download SonarQube
wget https://binaries.sonarsource.com/Distribution/sonarqube/sonarqube-10.0.0.68432.zip
unzip sonarqube-10.0.0.68432.zip
cd sonarqube-10.0.0.68432

# Start server
bin/linux-x86-64/sonar.sh start

# Access at http://localhost:9000
```

## Configuration Files

### sonar-project.properties
Main configuration file with project settings:
- Project identification
- Source paths
- Test paths
- Coverage reports
- Exclusions

### quality-profile.xml
Custom quality profile defining:
- Rule severity levels
- Complexity thresholds
- Code smell detection
- Security rules

### quality-gate.json
Quality gate conditions:
- Minimum coverage: 80%
- Maximum duplications: 3%
- Zero new bugs
- Zero new vulnerabilities
- Maximum 5 new code smells

## Running Analysis

### Local Analysis

```bash
# Install SonarQube scanner
npm install -g sonarqube-scanner

# Run tests with coverage
npm test

# Run SonarQube analysis
sonar-scanner
```

### CI/CD Integration

#### GitHub Actions
See `.github/workflows/code-quality.yml`

```yaml
- name: SonarQube Scan
  uses: sonarsource/sonarqube-scan-action@master
  env:
    SONAR_TOKEN: ${{ secrets.SONAR_TOKEN }}
    SONAR_HOST_URL: ${{ secrets.SONAR_HOST_URL }}
```

#### Jenkins
See `Jenkinsfile`

```groovy
stage('SonarQube Analysis') {
    withSonarQubeEnv('SonarQube') {
        sh 'npm run sonar'
    }
}
```

## Quality Metrics

### Coverage
- **Target**: ≥80% for new code
- **Measured**: Line and branch coverage
- **Tool**: Jest with lcov reporter

### Duplications
- **Target**: ≤3% duplicated lines
- **Impact**: Maintainability rating

### Complexity
- **Cognitive Complexity**: ≤15 per function
- **Cyclomatic Complexity**: Monitored

### Security
- **Vulnerabilities**: 0 tolerance
- **Security Hotspots**: 100% reviewed
- **Security Rating**: A required

### Maintainability
- **Code Smells**: ≤5 new issues
- **Technical Debt**: Monitored
- **Maintainability Rating**: A required

## Quality Gate

The quality gate ensures code meets quality standards before merge.

### Conditions

| Metric | Operator | Threshold | Severity |
|--------|----------|-----------|----------|
| Coverage | Less than | 80% | Error |
| Duplications | Greater than | 3% | Error |
| Maintainability | Worse than | A | Error |
| Reliability | Worse than | A | Error |
| Security | Worse than | A | Error |
| New Bugs | Greater than | 0 | Error |
| New Vulnerabilities | Greater than | 0 | Error |
| Code Smells | Greater than | 5 | Error |

### Checking Status

```bash
# Check quality gate status
curl -u admin:admin \
  "http://localhost:9000/api/qualitygates/project_status?projectKey=cicd-pipeline-demo"
```

## Custom Rules

### Creating Custom Rules

1. Navigate to Quality Profiles
2. Select JavaScript profile
3. Click "Activate More"
4. Search and activate rules
5. Set severity levels

### Recommended Rules

#### Security
- S2077: SQL injection detection
- S3330: Cookie security
- S5122: CORS validation
- S4426: Cryptography strength

#### Reliability
- S1116: Empty statements
- S1854: Dead stores
- S2589: Boolean checks

#### Maintainability
- S1067: Expression complexity
- S3776: Cognitive complexity
- S138: Function length

## Integration with IDEs

### VS Code
```bash
# Install SonarLint extension
ext install SonarSource.sonarlint-vscode
```

### IntelliJ IDEA
```
Settings → Plugins → SonarLint
```

## Troubleshooting

### Analysis Fails

```bash
# Check scanner version
sonar-scanner --version

# Increase memory
export SONAR_SCANNER_OPTS="-Xmx512m"

# Verbose output
sonar-scanner -X
```

### Quality Gate Fails

```bash
# Review detailed report
open http://localhost:9000/dashboard?id=cicd-pipeline-demo

# Check specific issues
# Navigate to: Issues → New Code
```

### Connection Issues

```bash
# Verify SonarQube is running
curl http://localhost:9000/api/system/status

# Check credentials
curl -u admin:admin http://localhost:9000/api/authentication/validate
```

## Best Practices

1. **Run Locally First**: Test before CI/CD
2. **Fix Issues Promptly**: Address new issues immediately
3. **Review Security Hotspots**: Don't ignore them
4. **Monitor Trends**: Track quality over time
5. **Customize Rules**: Adapt to your needs
6. **Set Realistic Gates**: Balance quality and velocity

## Metrics Dashboard

Access comprehensive metrics at:
```
http://localhost:9000/dashboard?id=cicd-pipeline-demo
```

### Key Views
- **Overview**: Summary of all metrics
- **Issues**: Detailed issue breakdown
- **Measures**: Historical trends
- **Code**: Browse analyzed code
- **Activity**: Recent analysis history

## Webhooks

Configure webhooks for external integrations:

```json
{
  "name": "GitHub Integration",
  "url": "https://api.github.com/repos/owner/repo/statuses/{SHA}",
  "secret": "your-secret-here"
}
```

## Reports

### Export Reports

```bash
# PDF report (requires plugin)
# Generate from UI: More → Download PDF

# JSON export
curl -u admin:admin \
  "http://localhost:9000/api/measures/component?component=cicd-pipeline-demo&metricKeys=bugs,vulnerabilities,code_smells,coverage,duplicated_lines_density" \
  -o sonar-report.json
```

## References

- [SonarQube Documentation](https://docs.sonarqube.org/)
- [JavaScript Rules](https://rules.sonarsource.com/javascript)
- [Quality Gates](https://docs.sonarqube.org/latest/user-guide/quality-gates/)
- [SonarScanner](https://docs.sonarqube.org/latest/analysis/scan/sonarscanner/)
