# Agentforce Poem Agent - Claude Development Guide

This document provides comprehensive information for Claude (and other AI assistants) to understand, maintain, and extend this Agentforce Poem Agent project.

---

## Project Overview

**Agent Name**: Poem Agent Bundle
**Purpose**: AI-powered agent that generates creative poems on any topic using web search for inspiration
**Tech Stack**: Salesforce Agentforce, Agent Script

**Architecture**: The agent uses the LLM directly for poem generation after retrieving inspiration via WebSearch. No custom Apex or Flow components are required.

---

## Project Structure

```
agentforce_1/
├── force-app/main/default/
│   ├── aiAuthoringBundles/
│   │   └── PoemAgentBundle/
│   │       └── PoemAgentBundle.agent     # Main agent script file
│   ├── bots/
│   │   └── PoemAgentBundle/
│   │       └── PoemAgentBundle.bot-meta.xml
│   ├── genAiFunctions/                   # Service Data Objects
│   ├── genAiPlugins/
│   └── genAiPlannerBundles/
├── specs/
│   └── agentSpec.yaml                    # Agent specification
├── CLAUDE.md                              # This file
├── package.json
└── sfdx-project.json
```

---

## Key Components

### Agent Script (PoemAgentBundle.agent)

**Location**: `force-app/main/default/aiAuthoringBundles/PoemAgentBundle/PoemAgentBundle.agent`

**Purpose**: Defines the agent's behavior, topics, and actions

**Key Sections**:
- `system`: Global instructions and messages
- `variables`: Agent state variables
- `topic poems`: Main topic for poem generation with WebSearch

**WebSearch Action Configuration**

The WebSearch action uses a special target format:
```yaml
actions:
    WebSearch:
        target: "standardInvocableAction://webSearchStream"
        source: "EmployeeCopilot__WebSearch"
```

**Important**: Unlike custom Apex actions that use `apex://Class.Name`, WebSearch uses `standardInvocableAction://webSearchStream`.

---

## How the Agent Works

### Poem Generation Flow

1. **User asks for a poem** → Agent extracts topic and style preference
2. **Agent uses WebSearch** → Searches web for inspiration on the topic
3. **LLM generates poem** → Creates poem directly using web search results as context
4. **Presents result** → Shows poem with citation sources

### Supported Poem Styles

- **Haiku**: Traditional 5-7-5 syllable structure
- **Sonnet**: Longer, structured poem with rhyme scheme
- **Acrostic**: Poem where first letters spell out the topic
- **Free Verse**: Unstructured, flowing poetry (default)

---

## WebSearch Integration Details

### Action Configuration

**In `reasoning.actions:`** (exposes to LLM):
```yaml
actions:
    WebSearch: @actions.WebSearch
```

**Topic-level `actions:`** (defines action):
```yaml
actions:
    WebSearch:
        target: "standardInvocableAction://webSearchStream"
        inputs:
            searchQuery: string (required)
            searchProvider: string (optional)
        outputs:
            webSearchSummary: object
            citationSources: object
```

---

## Development Workflow

### Deploy Changes to Org

```bash
sf project deploy start --source-dir force-app/main/default --target-org agentforce_1
```

### Publish Agent

```bash
sf agent publish authoring-bundle --api-name PoemAgentBundle --target-org agentforce_1
```

### Activate Agent

```bash
sf agent activate --api-name PoemAgentBundle --target-org agentforce_1
```

### Test Agent (Interactive)

```bash
sf agent preview --api-name PoemAgentBundle --target-org agentforce_1
```

**Note**: Preview may not work in all terminal environments due to raw mode requirements.

---

## Common Tasks

### Modify Agent Behavior

1. Edit `PoemAgentBundle.agent`
2. Update reasoning instructions as needed
3. Deploy, publish, and activate

### Add a New Poem Style

Simply update the agent's reasoning instructions to mention the new style option. The LLM will handle generating poems in that style.

Example:
```yaml
reasoning:
    instructions: ->
        | When a user asks for a poem:
        | 1. Extract the topic and style preference (haiku, sonnet, acrostic, limerick, or free verse)
        | 2. Use web search to find inspiration
        | 3. Create a poem in the requested style
```

### Debug Agent Issues

1. Check agent status: `sf agent list --target-org agentforce_1`
2. Review agent logs in Salesforce Setup
3. Test with preview (if available)
4. Verify all components are deployed

---

## Important Notes for Claude

### Target Types Reference

| Action Type | Target Format | Example |
|-------------|---------------|---------|
| Custom Apex | `apex://ClassName` | `apex://MyAction` |
| Flow | `flow://FlowName` | `flow://MyFlow` |
| Prompt Template | `prompt://TemplateName` | `prompt://MyPrompt` |
| Standard Invocable | `standardInvocableAction://actionName` | `standardInvocableAction://webSearchStream` |

### Managed Package Actions

Actions from managed packages (like `EmployeeCopilot__WebSearch`) use:
- `source: "Namespace__ActionName"` for reference
- `target: "standardInvocableAction://..."` for execution

### Agent Script Syntax Tips

1. **Two action blocks**: `reasoning.actions:` exposes to LLM, topic-level `actions:` defines configuration
2. **Variable types**: `linked` (from source), `mutable` (writable), `const` (constant)
3. **Topic transitions**: Use `@utils.transition to @topic.topicName`
4. **Instructions format**: Use `->` followed by `|` for multi-line instructions

---

## Troubleshooting

### Deployment Fails: "Can't edit an active bot version"

**Solution**: Deactivate first, then deploy
```bash
sf agent deactivate --api-name PoemAgentBundle --target-org agentforce_1
sf project deploy start ...
```

### WebSearch Not Found

**Error**: "We couldn't find the flow, prompt, or apex class: apex://EmployeeCopilot__WebSearch"

**Solution**: Use `standardInvocableAction://webSearchStream` instead of `apex://` prefix

### Agent Not Responding

**Checks**:
1. Agent is activated: `sf agent list`
2. Authoring bundle is published
3. Bot version matches published bundle
4. Check Salesforce Setup → Agentforce → Agents

---

## Resources

- [Agent Script Reference](https://developer.salesforce.com/docs/ai/agentforce/guide/ascript-reference.html)
- [Actions Documentation](https://developer.salesforce.com/docs/ai/agentforce/guide/ascript-ref-actions.html)
- [Salesforce CLI Agent Commands](https://developer.salesforce.com/docs/atlas.en-us.sfdx_cli_reference.meta/sfdx_cli_reference/cli_reference_agent_unified.htm)
