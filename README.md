# pwsh-rclone-serve

A cursed protocol adapter based on rclone, apache, and PowerShell.

## Overview

- Have you ever been in a situation where some proprietary business system *only* accepts SFTP as an integration protocol?
- Does this greatly upset you that even though they make copious amounts of money from you, they continue to refuse to implement any sensible form of integration using an actual API?
- Look no further, this project is for you!

## What does this solve?

```mermaid
flowchart LR
  db[("Data Source")]
  subgraph pwsh-rclone-serve
    pwsh["PowerShell Script<br>(db query / transform logic)"]
    apache["Web Server<br>(apache with cgi)"]
    rclone["rclone serve<br>(sftp) with optional caching"]
  end
  consumer["Consumer<br>(that only pulls from SFTP)"]

  consumer -->|SFTP| rclone -->|HTTP| apache -->|CGI| pwsh -->|Anything| db
```

## Usage

This project stands more as a template on how to build the setup, and less of an implemented solution. There is a container you can build and inject your own configs into.
