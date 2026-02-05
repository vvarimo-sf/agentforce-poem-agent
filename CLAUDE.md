# Agentforce Poem Agent - Claude Development Guide

This document provides comprehensive information for Claude (and other AI assistants) to understand, maintain, and extend this Agentforce Poem Agent project.

---

## Project Overview

**Agent Name**: Poem Agent Bundle
**Purpose**: AI-powered agent that generates creative poems on any topic using web search for inspiration
**Tech Stack**: Salesforce Agentforce, Agent Script, Apex, Flows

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
│   ├── classes/
│   │   └── PoemGenerator.cls             # Apex class for poem generation
│   ├── flows/
│   │   └── GeneratePoemFlow.flow-meta.xml # Flow for agent integration
│   ├── genAiFunctions/                   # Service Data Objects
│   ├── genAiPlugins/
│   └── genAiPlannerBundles/
├── specs/
│   └── agentSpec.yaml                    # Agent specification
├── package.json
└── sfdx-project.json
```

---

## Key Components

### 1. Agent Script (PoemAgentBundle.agent)

**Location**: `force-app/main/default/aiAuthoringBundles/PoemAgentBundle/PoemAgentBundle.agent`

**Purpose**: Defines the agent's behavior, topics, and actions

**Key Sections**:
- `system`: Global instructions and messages
- `variables`: Agent state variables
- `topic poems`: Main topic for poem generation with WebSearch

**Important: WebSearch Action Configuration**

The WebSearch action uses a special target format:
```yaml
actions:
    WebSearch:
        target: "standardInvocableAction://webSearchStream"
        source: "EmployeeCopilot__WebSearch"
```

**Critical Discovery**: Unlike custom Apex actions that use `apex://Class.Name`, WebSearch uses `standardInvocableAction://webSearchStream`.

---

### 2. Apex Class (PoemGenerator.cls)

**Location**: `force-app/main/default/classes/PoemGenerator.cls`

**Purpose**: Generates poems based on topic and style

**Key Methods**:
- `generatePoem(List<PoemRequest>)`: Invocable method called by Flow
- `generateHaiku(String topic)`: Creates 5-7-5 haiku
- `generateSonnet(String topic)`: Creates sonnet-style poem
- `generateAcrostic(String topic)`: Creates acrostic poem
- `generateFreeVerse(String topic)`: Creates free verse poem

**PoemRequest Parameters**:
- `topic`: The poem subject
- `style`: haiku, sonnet, acrostic, or free verse
- `inspiration`: Optional web search results (reserved for future use)

---

### 3. Flow (GeneratePoemFlow.flow-meta.xml)

**Location**: `force-app/main/default/flows/GeneratePoemFlow.flow-meta.xml`

**Purpose**: Connects agent to Apex class

**Input Variables**:
- `topic` (String): Poem subject
- `style` (String): Poem style
- `inspiration` (String): Optional web search inspiration

**Output Variables**:
- `poem` (String): Generated poem text

---

## WebSearch Integration Details

### How It Works

1. **User asks for a poem** → Agent extracts topic and style
2. **Agent uses WebSearch** → Searches web for inspiration on the topic
3. **Agent generates poem** → Creates poem enhanced with found inspiration
4. **Presents result** → Shows poem with sources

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

### Add a New Poem Style

1. Add new style method in `PoemGenerator.cls`:
```apex
private static String generateLimerick(String topic) {
    // Your limerick logic
}
```

2. Update `createPoem()` method to handle new style

3. Update agent instructions to mention new style option

4. Deploy, publish, and activate

### Modify Agent Behavior

1. Edit `PoemAgentBundle.agent`
2. Update reasoning instructions as needed
3. Deploy, publish, and activate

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
