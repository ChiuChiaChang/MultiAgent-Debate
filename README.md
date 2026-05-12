# WebAI-Discuss

WebAI-Discuss is a multi-agent AI debate platform designed for internal LLM environments.
Users can submit a topic or question, and 51 AI experts (“Agents”) will begin an autonomous debate and discussion process from different perspectives.

Each debate round allows the 51 agents to:

* Analyze previous arguments
* Vote or choose positions
* Continue defending or changing opinions
* Expand the discussion collaboratively

The debate can continue indefinitely until the user decides to stop the session.
Once stopped, WebAI-Discuss automatically generates a final AI discussion report, including:

* Debate summary
* Key arguments
* Consensus results
* Minority opinions
* Voting trends
* Final recommendations

## Features

* Multi-Agent AI Debate System
* 51 Independent AI Expert Roles
* Continuous Round-Based Discussion
* Dynamic Position Switching
* Auto Voting / Consensus Analysis
* Final AI Report Generation
* Internal LLM API Support
* Pluggable LLM Backend Architecture
* Web-Based UI
* IIS Hosted Application

## Environment

* Web Server: IIS 6 Enabled Application
* Backend: ASP.NET / C#
* LLM Backend: Replaceable / Customizable
* Supports Internal AI Infrastructure
* Supports OpenAI-Compatible APIs
* Supports Local vLLM / Ollama / Custom AI Gateway

## Example Workflow

1. User enters a discussion topic
2. 51 AI agents start debating
3. Each round generates new arguments and decisions
4. Agents may change stance based on debate results
5. User monitors debate in real time
6. User stops discussion at any time
7. System generates final structured report

## Example Use Cases

* Technical architecture review
* Product strategy discussion
* Risk analysis
* Internal policy evaluation
* AI-assisted brainstorming
* Multi-perspective decision making
* Enterprise knowledge discussion

## Design Philosophy

WebAI-Discuss is designed to simulate real-world expert discussions inside an enterprise AI environment, enabling organizations to:

* Explore multiple viewpoints
* Reduce single-model bias
* Generate deeper analysis
* Improve decision quality
* Create reusable discussion knowledge

## Future Roadmap

* Agent personality customization
* Team-based debate mode
* RAG knowledge integration
* PDF / PPT report export
* Real-time visualization dashboard
* Multi-language debate support
* Voice discussion mode
* Graph-based argument analysis
