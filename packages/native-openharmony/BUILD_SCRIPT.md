# Build Script for OpenHarmony Integration

This script builds the OpenCode web application and integrates it into the OpenHarmony native project.

## Usage

```bash
# From root directory
./packages/native-openharmony/build.sh
```

## Process

1. Build the web application
2. Copy build files to OpenHarmony project
3. Verify integration
4. Provide build summary

## Output

Web app will be available in `packages/native-openharmony/entry/src/main/resources/rawfile/`

## Requirements

- Bun (for building web app)
- OpenHarmony development environment (for building native app)

## Troubleshooting

If the script fails:

1. Check that Bun is installed and in PATH
2. Verify the web app builds successfully
3. Check file permissions
4. Review error messages in output
