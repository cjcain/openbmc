# Secure Image Signing Documentation

## Overview

This document describes the secure image signing infrastructure used in the OpenBMC build system. The signing framework enables cryptographic signing of various firmware components (U-Boot, Linux kernel, rootfs files) using a remote signing server, ensuring the integrity and authenticity of the built images.

## Architecture

### Core Components

1. **sfclient** - The signing framework client tool that communicates with a remote signing server. Provides `sf_client` tool.
2. **sfclient-socsec-helper** - A wrapper script that adapts the `sf_client` tool to work with the `socsec` utility
3. **Remote Signing Server** - A secure server that holds private keys and performs signing operations

### Signing Flow

```
Build System → sf_client → SSH Tunnel → Remote Signing Server
                    ↓
              Signed Image
```

## Setup and Configuration

### Required Environment Variables

To enable secure signing, the following environment variables must be set:

| Variable | Purpose | Example |
|----------|---------|---------|
| `SFCLIENT_SIGN_ENABLE` | Master switch to enable signing | `1` |
| `UBOOT_SIGN_KEYNAME` | Name of the U-Boot signing key on the server | `rsa_oem_fitimage_key` |
| `SOCSEC_SIGN_KEY` | Name of the SoC security signing project | Project name on signing server |
| `SF_PKCS11_CONFIG` | Path to PKCS#11 configuration JSON file | `/path/to/config.json` |
| `SSH_AGENT_PID` | SSH agent process ID for authentication | Set by SSH agent |
| `SSH_AUTH_SOCK` | SSH agent socket path for authentication | Set by SSH agent |

> **Important:** For BitBake to access these environment variables during the build process, they must be added to `BB_ENV_PASSTHROUGH_ADDITIONS`. This can be done in your `local.conf` or a layer configuration file:
> ```
> BB_ENV_PASSTHROUGH_ADDITIONS += "SFCLIENT_SIGN_ENABLE UBOOT_SIGN_KEYNAME SOCSEC_SIGN_KEY SF_PKCS11_CONFIG SSH_AGENT_PID SSH_AUTH_SOCK"
> ```

### PKCS#11 Configuration File

The `SF_PKCS11_CONFIG` file is a JSON configuration that contains connection details and project definitions for the signing server:

```json
{
  "epwd": "/home/username/private/sb_signing/epwd.txt",
  "private-key": "/home/username/.ssh/id_ecdsa_signing",
  "projects": [
    {
      "hash-algorithm": "sha512",
      "key-type": "rsa",
      "name": "sign_rsa_ibm_p10_bmc_uboot"
    },
    {
      "hash-algorithm": "sha512",
      "key-type": "rsa",
      "name": "sign_rsa_ibm_p10_bmc_aspeed"
    },
    {
      "hash-algorithm": "sha512",
      "key-type": "rsa",
      "name": "sign_ibm_p11_bmc_ima_rsa"
    }
  ],
  "url": "sftp://username@signing-server.example.com:10022"
}
```

**Configuration Fields:**
- `epwd`: Path to file containing the encrypted password for the signing server
- `private-key`: Path to SSH private key for authentication to the signing server
- `projects`: Array of signing projects available on the server, each with:
  - `name`: Project name used in signing requests (e.g., referenced by `SOCSEC_SIGN_KEY`, `UBOOT_SIGN_KEYNAME`)
  - `hash-algorithm`: Hash algorithm used for signing (typically `sha512`)
  - `key-type`: Type of cryptographic key (typically `rsa`)
- `url`: SFTP URL to the signing server (format: `sftp://user@host:port`)
## Requesting Access to the Signing Server

### New Signer Setup

Before you can use the signing server, you need to generate an SSH key and request access from the signing server administrators.
For development and testing, you can just request access to the test signing server.

#### 1. Generate SSH Key

The SSH key **MUST** meet the following requirements:
- Must be passphrase encrypted (protects the key from unauthorized use, especially on network file systems)
- Must be unique and not reused from existing key pairs (ensures past exposures don't affect current security)
- Should not have the passphrase stored in the filesystem (defeats the purpose of encryption)

Run the following command from the Linux machine you will use to interact with the signing server:

> **Note:** This operation may take a few minutes to complete

```bash
$ ssh-keygen -t ecdsa -b 521 -a 300 -m PEM
Generating public/private ecdsa key pair.
Enter file in which to save the key (/home/username/.ssh/id_ecdsa): /home/username/.ssh/id_ecdsa_sign
Enter passphrase (empty for no passphrase): [enter a strong passphrase]
Enter same passphrase again: [re-enter passphrase]
Your identification has been saved in /home/username/.ssh/id_ecdsa_sign.
Your public key has been saved in /home/username/.ssh/id_ecdsa_sign.pub.
The key fingerprint is:
SHA256:xxxxxxxxxxxxxxx username@localhost
The key's randomart image is:
+---[ECDSA 521]---+
|   .=.o          |
|  .o.= o .       |
|o+ o * .         |
|E . o            |
+----[SHA256]-----+
```

#### 2. Verify Key Format

Some versions of Linux/OpenSSH use an alternate encoding format for the private key file that doesn't work with `sf_client`. Verify your key format:

**Correct format (PEM):**
```bash
$ head -n 1 ~/.ssh/id_ecdsa_sign
-----BEGIN EC PRIVATE KEY-----
```

**Incorrect format (OpenSSH):**
```bash
$ head -n 1 ~/.ssh/id_ecdsa_sign
-----BEGIN OPENSSH PRIVATE KEY-----
```

If you have the incorrect format, reformat the key using:
```bash
$ ssh-keygen -p -f ~/.ssh/id_ecdsa_sign -m pem
```

This will prompt you for the current passphrase and ask for a new one. You can use the same passphrase. After reformatting, verify the key format again.

#### 3. Request Access

Send an email to the signing server administrators with the following information:

**To:** caleb.leavesley@ibm.com, Daniel.Frink@ibm.com, cjengel@us.ibm.com

**Subject:** Request for Signing Server Access

**Email Body:**
- Attach or include the contents of your public key file (e.g., `/home/username/.ssh/id_ecdsa_sign.pub`)
- Specify the project name(s) you are requesting access to (e.g., `sign_rsa_ibm_p10_bmc_uboot`)
- Provide the userid to create on the signing server (e.g., your IBM intranet ID)

**Example:**
```
Hello,

I would like to request access to the signing server for OpenBMC development.

Public Key: [paste contents of ~/.ssh/id_ecdsa_sign.pub]

Requested Projects:
- sign_rsa_ibm_p10_bmc_uboot
- sign_rsa_ibm_p10_bmc_aspeed
- sign_ibm_p11_bmc_ima_rsa

Requested Userid: myuserid

Thank you,
[Your Name]
```

Once access is granted, you will receive the signing server URL and any additional configuration details needed to populate your `SF_PKCS11_CONFIG` file.

### Using SSH Agent for Passphrase Management

Since your SSH key is passphrase-protected (as required for security), you need a way to avoid entering the passphrase repeatedly during the build process. This is where `ssh-agent` comes in.

#### How SSH Agent Works

`ssh-agent` is a program that holds your decrypted SSH private keys in memory, allowing `sf_client` to use them without prompting for the passphrase each time. Here's how it works:

1. **Start the SSH agent**: The agent runs as a background process
2. **Add your key**: You provide the passphrase once to load your key into the agent's memory
3. **Build process**: During the build, `sf_client` communicates with the agent through the `SSH_AUTH_SOCK` socket
4. **Automatic authentication**: The agent provides the key to `sf_client` without requiring the passphrase again

#### Setting Up SSH Agent

Before starting your build, set up the SSH agent:

```bash
# Start ssh-agent and set environment variables
eval $(ssh-agent)

# Add your signing key (you'll be prompted for the passphrase once)
ssh-add ~/.ssh/id_ecdsa_sign
Enter passphrase for /home/username/.ssh/id_ecdsa_sign: [enter your passphrase]
Identity added: /home/username/.ssh/id_ecdsa_sign

# Verify the key is loaded
ssh-add -l
521 SHA256:xxxxxxxxxxxxxxx /home/username/.ssh/id_ecdsa_sign (ECDSA)
```

The `eval $(ssh-agent)` command automatically sets two critical environment variables:
- `SSH_AUTH_SOCK`: Path to the Unix socket for communicating with the agent
- `SSH_AGENT_PID`: Process ID of the ssh-agent

These variables are passed to BitBake (via `BB_ENV_PASSTHROUGH_ADDITIONS`) and then to `sf_client`, enabling passwordless SSH authentication to the signing server throughout the build.

#### SSH Agent Session Management

**Important Notes:**
- The SSH agent runs only for your current shell session
- If you close your terminal, you'll need to start the agent and add your key again
- For long-running builds, ensure the agent remains active
- You can check if your key is still loaded with: `ssh-add -l`

**To stop the agent when done:**
```bash
ssh-agent -k
```

This approach provides security (passphrase-protected key) while maintaining convenience (no repeated passphrase prompts during builds).



## Integration Points

### 1. sfclient Recipe (`meta-ibm/recipes-support/sfclient/sfclient_git.bb`)

This recipe brings in the signing framework client from the open-power/sb-signing-framework repository.

**Key Features:**
- Builds the `sf_client` tool with PKCS#11 support
- Installs the `sfclient-socsec-helper` wrapper script
- Provides native and nativesdk variants for build-time signing
- Requires libssh support in curl (not libssh2)

**Dependencies:**
- json-c
- curl (with libssh)
- openssl
- jq

### 2. U-Boot Signing

#### U-Boot Tools (`meta-ibm/recipes-bsp/u-boot/u-boot-tools_%.bbappend`)

When `SFCLIENT_SIGN_ENABLE=1`, the `uboot-mkimage` tool is wrapped with environment variables:
- `OPENSSL_ENGINES` - Path to OpenSSL engine libraries
- `PKCS11_MODULE_PATH` - Path to the PKCS#11 module (`libsf_pkcs11.so`)
- `SF_PKCS11_CONFIG` - Configuration file path
- `SSH_AUTH_SOCK` and `SSH_AGENT_PID` - SSH authentication

#### U-Boot Build (`meta-ibm/recipes-bsp/u-boot/u-boot-aspeed-sdk_%.bbappend`)

- Adds `sfclient-native` as a build dependency
- Sets `SOCSEC_SIGN_HELPER` to use `sfclient-socsec-helper`
- Marks `do_deploy` task as requiring network access

#### U-Boot Deployment (`meta-ibm/recipes-bsp/u-boot/u-boot-aspeed-sdk_2019.04.bbappend`)

During deployment for p10bmc platforms:
1. Retrieves the public key from the signing server using `sf_client -project "getpubkey"`
2. Uses the public key for verification purposes
3. Supports both little-endian and big-endian key ordering (p10bmc uses little-endian for historical reasons)

### 3. Linux Kernel Signing (`meta-ibm/recipes-kernel/linux/linux-aspeed_%.bbappend`)

When secure signing is enabled:

**Validation:**
- Checks that required environment variables are set (`SF_PKCS11_CONFIG`, `SSH_AUTH_SOCK`, `SSH_AGENT_PID`)
- Fails the build if any required variable is missing

**Configuration:**
- Sets `SPL_SIGN_KEYDIR` and `UBOOT_SIGN_KEYDIR` to PKCS#11 URIs (e.g., `pkcs11:object=rsa_oem_fitimage_key`)
- Configures mkimage to use PKCS#11 signing (`-N pkcs11`)
- Adds `sfclient-native` and `libp11-native` as dependencies
- Marks `do_assemble_fitimage_initramfs` task as requiring network access

### 4. SoC Security Signing (`meta-ibm/recipes-aspeed/python/socsec_%.bbappend`)

The `socsec` tool is wrapped with signing environment variables when `SFCLIENT_SIGN_ENABLE=1`:
- `SF_PKCS11_CONFIG`
- `SSH_AUTH_SOCK`
- `SSH_AGENT_PID`

### 5. IMA/EVM Rootfs Signing (`meta-ibm/classes/sfclient-ima-evm-rootfs.bbclass`)

This class extends the standard IMA/EVM signing to use the remote signing server.
**Note** that IMA signing requires additional setup which is not fully covered in this summary.

**Process:**
1. Exports file hashes from the rootfs using `evmctl export_evmhash`
2. Removes problematic entries with non-ASCII characters
3. Sends the hash batch to the signing server using `sf_client -m "sign"`
4. Imports the signed hashes back into the rootfs using `evmctl import_evmsig`
5. Clears signatures from specific files (e.g., `/etc/nslcd.conf`) that need runtime modification

**Key Parameters:**
- `-m "sign"` - Sign mode
- `-p "${IMA_EVM_PRIVKEY}"` - Signing project name
- `-c "RequestToSignBatch"` - Batch signing command
- `-b` - Batch mode flag

### 6. Helper Script (`sfclient-socsec-helper`)

This script bridges the gap between `socsec` and `sf_client`:

**Functionality:**
1. Reads hash data from stdin (provided by socsec)
2. Writes hash to a temporary file
3. Calls `sf_client` to sign the hash
4. Retrieves the public key from the signing server
5. Writes the signed hash to stdout (consumed by socsec)

**Usage by socsec:**
```bash
socsec --signing_helper sfclient-socsec-helper --key <key-name> ...
```

### 7. Curl Configuration (`meta-ibm/recipes-support/curl/curl_%.bbappend`)

Special configuration for curl to support the signing framework:
- Enables libssh support (not libssh2) for native builds when signing is enabled
- Required because `sf_client` specifically needs libssh

## Signing Workflow Examples

### U-Boot FIT Image Signing

```
1. Build system generates FIT image
2. mkimage calls PKCS#11 engine
3. PKCS#11 engine loads libsf_pkcs11.so
4. libsf_pkcs11.so communicates with sf_client
5. sf_client connects to signing server via SSH
6. Signing server signs the image hash
7. Signature is returned and embedded in FIT image
```

### Rootfs IMA/EVM Signing

```
1. evmctl exports all file hashes to JSON
2. JSON is sent to signing server via sf_client
3. Signing server signs all hashes in batch
4. Signed hashes returned in JSON format
5. evmctl imports signatures into extended attributes
6. Files in rootfs now have security.ima and security.evm attributes
```

### SoC Secure Boot Signing

```
1. socsec generates hash of boot component
2. socsec calls sfclient-socsec-helper with hash on stdin
3. Helper script calls sf_client to sign hash
4. Helper script retrieves public key for verification
5. Signed hash returned to socsec on stdout
6. socsec verifies signature and completes boot image
```

## Security Considerations

### SSH Authentication
- Uses SSH agent for authentication to the signing server
- Private keys never leave the developer's machine
- SSH agent must be running and have the appropriate key loaded

### Network Access
- Build tasks that perform signing require network access
- Marked with `[network] = "1"` in BitBake recipes
- Ensures signing server is accessible during build

### Key Management
- Private signing keys remain on the secure signing server
- Only public keys are retrieved and embedded in images
- Key names (not keys themselves) are specified in configuration

### Configuration Security
- `SF_PKCS11_CONFIG` contains sensitive information (encrypted password, SSH key path)
- Should be protected with appropriate file permissions
- Not committed to version control

## Troubleshooting

### Common Issues

**"SF_PKCS11_CONFIG is unset"**
- Ensure the environment variable is exported before building
- Verify the path points to a valid JSON configuration file

**"Signing with sfclient but one of ... is unset"**
- Check that SSH agent is running: `ssh-add -l`
- Verify all required environment variables are set
- Ensure SSH_AUTH_SOCK and SSH_AGENT_PID are exported

**Network connectivity issues**
- Verify signing server URL in SF_PKCS11_CONFIG
- Check SSH connectivity: `ssh -T <signing-server>`
- Ensure firewall allows outbound SSH connections
- Add server to known host: `ssh-keyscan -p <signing server port> <signing-server> >> ~/.ssh/known_hosts`

**PKCS#11 module not found**
- Verify sfclient-native is built and installed
- Check that libsf_pkcs11.so exists in the expected location

## References

- Signing Framework Repository: https://github.com/open-power/sb-signing-framework
- IMA/EVM Documentation: meta-security/meta-integrity
- PKCS#11 Standard: https://docs.oasis-open.org/pkcs11/

## Example Configuration
### In local.conf or layer configuration:

```bash
# Add environment variables to BitBake's passthrough list
BB_ENV_PASSTHROUGH_ADDITIONS += "SFCLIENT_SIGN_ENABLE UBOOT_SIGN_KEYNAME SOCSEC_SIGN_KEY SF_PKCS11_CONFIG SSH_AGENT_PID SSH_AUTH_SOCK"
```

### In your shell environment before building:


```bash
# Enable secure signing
export SFCLIENT_SIGN_ENABLE=1

# Set key names
export UBOOT_SIGN_KEYNAME="sign_rsa_ibm_p10_bmc_uboot"
export SOCSEC_SIGN_KEY="sign_rsa_ibm_p10_bmc_aspeed_2"

# Set PKCS#11 configuration
export SF_PKCS11_CONFIG="/path/to/sf-pkcs11-config.json"

# Start SSH agent and add key
eval $(ssh-agent)
ssh-add ~/.ssh/signing_server_key

# SSH agent automatically sets:
# - SSH_AGENT_PID
# - SSH_AUTH_SOCK

# Build with signing enabled
bitbake obmc-phosphor-image