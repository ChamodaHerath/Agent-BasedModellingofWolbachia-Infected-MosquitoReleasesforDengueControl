# Agent-Based Modelling of Wolbachia-Infected Mosquito Releases for Dengue Control

This repository contains a NetLogo agent-based model (ABM) designed to simulate and evaluate the release of *Wolbachia*-infected mosquitoes as a strategy for Dengue control, specifically tailored for the urban environment of Colombo, Sri Lanka.

## Overview

Dengue is a significant public health challenge in Sri Lanka. The *Wolbachia* method involves introducing *Wolbachia* bacteria into *Aedes aegypti* mosquito populations. This bacteria reduces the mosquito's ability to transmit viruses like Dengue and utilizes unique biological mechanisms to replace the wild population.

### Key Biological Mechanisms

1.  **Cytoplasmic Incompatibility (CI):** When a *Wolbachia*-infected male mates with a wild (uninfected) female, the resulting eggs are non-viable.
2.  **Maternal Transmission:** *Wolbachia*-infected females pass the bacteria to all their offspring, regardless of the male's infection status.
3.  **Pathogen Interference:** *Wolbachia* significantly reduces the viral load of Dengue within the mosquito, making them ineffective vectors.

---

## Model Features

### 1. Agent Logic
The model features three primary breeds:
*   **Mosquitoes:** Individual agents with life cycles (egg, larvae, adult), energy management, and complex behavioral states (seeking mate, seeking blood, seeking water).
*   **Humans:** Act as the primary blood source for female mosquitoes. Their "accessibility" (influenced by housing and surroundings) determines the success rate of mosquito biting.
*   **Breeding Sites:** Classified into different types (Buckets, Construction Sites, Canals, Puddles) with varying carrying capacities and survival rates for larvae.

### 2. Behavioral Dynamics
*   **Olfactory Sensing:** Mosquitoes use "smell" logic to navigate. Hungry females seek humans within a specific radius, while gravid females seek nearby water sources.
*   **Movement:** Combines a random walk with directed flight toward scents, further influenced by dynamic wind conditions.
*   **Population Dynamics:** Realistic lifespan (males: 3–6 days, females: 8–22 days) and temperature-dependent larval development.

### 3. Environmental Factors
*   **Monsoon Mode:** Simulates rainy seasons by increasing wind speeds, creating temporary puddles (new breeding sites), and occasionally flushing out larvae from existing sites.
*   **Obstacles:** Urban structures hinder mosquito movement and influence human accessibility.
*   **Temperature:** Directly impacts the hatch rate of larvae in breeding sites.

---

## How to Use

### Prerequisites
*   [NetLogo](https://ccl.northwestern.edu/netlogo/) (Version 6.4.0 or later recommended).

### Running the Model
1.  Open `Wolbachia_Mosquito_Model.nlogo` in NetLogo.
2.  Click the **setup** button to initialize the environment, humans, and wild mosquito population.
3.  Click the **go** button to start the simulation.
4.  Use the **Release Wolbachia** button to introduce infected mosquitoes into the system.
5.  Monitor results via the **Population Dynamics** plot and adult population monitors.

### Adjustable Parameters
*   **Release Strategy:** Toggle between `centralized` (single release point) and `distributed` (multiple release batches across the map).
*   **Monsoon Mode:** Enable to see how weather patterns affect the spread of *Wolbachia*.
*   **Temperature:** Adjust to simulate seasonal changes and their impact on mosquito growth.

---

## Experiments Included
The model is designed to facilitate several experiments:
*   **Strategy Comparison:** Evaluate the efficiency of centralized vs. distributed release in achieving population replacement (the "80% threshold").
*   **Urban Impact:** Use the **Add Construction Site** button to simulate "super breeding sites" and observe how they hinder or help the replacement process.
*   **Weather Resilience:** Test the stability of *Wolbachia* establishment under monsoon conditions.

---

## Success Criteria
The simulation considers the intervention successful if:
1.  The wild mosquito population is entirely eliminated.
2.  The *Wolbachia* replacement threshold (typically 80% of the total population) is reached and maintained.

---

## Credits
This project was developed as part of a Group Project for the module **CM4690 - Introduction to Agent-based Modelling** at the University of Moratuwa.
