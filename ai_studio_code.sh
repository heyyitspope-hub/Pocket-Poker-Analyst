# Create project directories
mkdir -p pocket-poker-analyst/utils
mkdir -p pocket-poker-analyst/services
mkdir -p pocket-poker-analyst/components
cd pocket-poker-analyst

# Create index.tsx
cat > index.tsx << 'EOF'
import React from 'react';
import ReactDOM from 'react-dom/client';
import { App } from './App';

const rootElement = document.getElementById('root');
if (!rootElement) {
  throw new Error("Could not find root element to mount to");
}

const root = ReactDOM.createRoot(rootElement);
root.render(
  <React.StrictMode>
    <App />
  </React.StrictMode>
);

if ('serviceWorker' in navigator) {
  window.addEventListener('load', () => {
    navigator.serviceWorker.register('/sw.js').then(registration => {
      console.log('SW registered');
    }).catch(registrationError => {
      console.log('SW registration failed: ', registrationError);
    });
  });
}
EOF

# Create metadata.json
cat > metadata.json << 'EOF'
{
  "name": "Pocket Poker Analyst",
  "description": "A real-time poker hand strength analyzer using Gemini Vision for card recognition and local Monte Carlo simulations for probability stats.",
  "requestFramePermissions": []
}
EOF

# Create index.html
cat > index.html << 'EOF'
<!DOCTYPE html>
<html lang="en">
  <head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <meta name="theme-color" content="#0f172a" />
    <meta name="description" content="Real-time poker hand strength analyzer" />
    <title>Pocket Poker Analyst</title>
    <link rel="manifest" href="/manifest.json" />
    <link rel="icon" type="image/svg+xml" href="/icon.svg" />
    <link rel="apple-touch-icon" href="/icon.svg" />
    <script src="https://cdn.tailwindcss.com"></script>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
    <style>
      body {
        font-family: 'Inter', sans-serif;
        background-color: #0f172a; /* Slate 900 */
        color: #e2e8f0;
      }
      /* Custom scrollbar for stats */
      ::-webkit-scrollbar {
        width: 6px;
      }
      ::-webkit-scrollbar-track {
        background: #1e293b; 
      }
      ::-webkit-scrollbar-thumb {
        background: #475569; 
        border-radius: 3px;
      }
    </style>
  <script type="importmap">
{
  "imports": {
    "react-dom/": "https://esm.sh/react-dom@^19.2.3/",
    "@google/genai": "https://esm.sh/@google/genai@^1.33.0",
    "react/": "https://esm.sh/react@^19.2.3/",
    "react": "https://esm.sh/react@^19.2.3",
    "recharts": "https://esm.sh/recharts@^3.6.0",
    "lucide-react": "https://esm.sh/lucide-react@^0.561.0",
    "vite": "https://esm.sh/vite@^7.3.0",
    "@vitejs/plugin-react": "https://esm.sh/@vitejs/plugin-react@^5.1.2"
  }
}
</script>
</head>
  <body>
    <div id="root"></div>
    <script type="module" src="/index.tsx"></script>
  </body>
</html>
EOF

# Create types.ts
cat > types.ts << 'EOF'
export enum Suit {
  Hearts = 'h',
  Diamonds = 'd',
  Clubs = 'c',
  Spades = 's'
}

export enum Rank {
  Two = '2',
  Three = '3',
  Four = '4',
  Five = '5',
  Six = '6',
  Seven = '7',
  Eight = '8',
  Nine = '9',
  Ten = '10',
  Jack = 'J',
  Queen = 'Q',
  King = 'K',
  Ace = 'A'
}

export interface Card {
  rank: Rank;
  suit: Suit;
}

export enum HandRank {
  HighCard = 'High Card',
  Pair = 'Pair',
  TwoPair = 'Two Pair',
  ThreeOfAKind = 'Three of a Kind',
  Straight = 'Straight',
  Flush = 'Flush',
  FullHouse = 'Full House',
  FourOfAKind = 'Four of a Kind',
  StraightFlush = 'Straight Flush'
}

export interface HandStats {
  [key: string]: number; // Percentage 0-100
}

export interface SimulationResult {
  stats: HandStats;
  winRate: number;
  tieRate: number;
}

export interface PlayerInfo {
  name?: string;
  action?: string; // e.g. "BET", "CHECK", "FOLD"
  betAmount?: string;
}

export interface VisionResponse {
  holeCards: string[];
  communityCards: string[];
  playerCount?: number;
  potSize?: string;
  activePlayers?: PlayerInfo[];
}

export interface AdviceResponse {
  action: 'FOLD' | 'CALL' | 'RAISE';
  confidence: number; // 0-100
  reasoning: string;
  opponentAnalysis?: string; // Bluff detection / Player reading
}
EOF

# Create constants.ts
cat > constants.ts << 'EOF'
import { Rank, Suit, HandRank } from './types';

export const SUITS = [Suit.Hearts, Suit.Diamonds, Suit.Clubs, Suit.Spades];
export const RANKS = [
  Rank.Two, Rank.Three, Rank.Four, Rank.Five, Rank.Six, Rank.Seven,
  Rank.Eight, Rank.Nine, Rank.Ten, Rank.Jack, Rank.Queen, Rank.King, Rank.Ace
];

export const RANK_VALUES: Record<Rank, number> = {
  [Rank.Two]: 2,
  [Rank.Three]: 3,
  [Rank.Four]: 4,
  [Rank.Five]: 5,
  [Rank.Six]: 6,
  [Rank.Seven]: 7,
  [Rank.Eight]: 8,
  [Rank.Nine]: 9,
  [Rank.Ten]: 10,
  [Rank.Jack]: 11,
  [Rank.Queen]: 12,
  [Rank.King]: 13,
  [Rank.Ace]: 14,
};

export const HAND_RANK_ORDER = [
  HandRank.HighCard,
  HandRank.Pair,
  HandRank.TwoPair,
  HandRank.ThreeOfAKind,
  HandRank.Straight,
  HandRank.Flush,
  HandRank.FullHouse,
  HandRank.FourOfAKind,
  HandRank.StraightFlush,
];

// Colors for UI
export const SUIT_COLORS: Record<Suit, string> = {
  [Suit.Hearts]: 'text-red-500',
  [Suit.Diamonds]: 'text-blue-500', // Standard 4-color deck: Diamonds are Blue
  [Suit.Clubs]: 'text-green-500',   // Standard 4-color deck: Clubs are Green
  [Suit.Spades]: 'text-gray-200',   // Standard 4-color deck: Spades are Black (White in dark mode)
};

export const SUIT_ICONS: Record<Suit, string> = {
  [Suit.Hearts]: '♥',
  [Suit.Diamonds]: '♦',
  [Suit.Clubs]: '♣',
  [Suit.Spades]: '♠',
};
EOF

# Create utils/pokerLogic.ts
cat > utils/pokerLogic.ts << 'EOF'
import { Card, HandRank, HandStats, Rank, Suit, SimulationResult } from '../types';
import { RANKS, SUITS, RANK_VALUES, HAND_RANK_ORDER } from '../constants';

// --- Helpers ---

const getCardId = (card: Card) => `${card.rank}${card.suit}`;

const parseCard = (cardStr: string): Card | null => {
  const clean = cardStr.trim();
  if (clean.length < 2) return null;
  const suitChar = clean.slice(-1).toLowerCase();
  const rankChar = clean.slice(0, -1);

  const suit = Object.values(Suit).find(s => s === suitChar);
  const rank = Object.values(Rank).find(r => r === rankChar);

  if (suit && rank) {
    return { suit, rank };
  }
  return null;
};

// --- Advanced Evaluator for Equity ---

// Returns a comparable score. 
// Format: Tier (0-8) * 10^10 + Kicker1 * 10^8 + Kicker2 * 10^6 ...
// This allows strict numerical comparison: handA > handB
const evaluateHandScore = (cards: Card[]): { rank: HandRank, score: number } => {
  const values = cards.map(c => RANK_VALUES[c.rank]).sort((a, b) => b - a);
  const suits = cards.map(c => c.suit);

  // Helper: Check Flush
  const getFlushSuit = (): Suit | null => {
    const counts: Record<string, number> = {};
    for (const s of suits) {
      counts[s] = (counts[s] || 0) + 1;
      if (counts[s] >= 5) return s;
    }
    return null;
  };

  // Helper: Check Straight
  // Returns high card of straight or -1
  const getStraightHigh = (vals: number[]): number => {
    const unique = Array.from(new Set(vals)); // Already sorted desc from parent? No, input vals might not be uniqueness sorted
    unique.sort((a, b) => b - a);
    
    // Ace low support
    if (unique.includes(14)) unique.push(1);

    let streak = 0;
    for (let i = 0; i < unique.length - 1; i++) {
      if (unique[i] - unique[i+1] === 1) {
        streak++;
      } else {
        streak = 0;
      }
      if (streak >= 4) {
        return unique[i - 3];
      }
    }
    return -1;
  };

  // Helper: Count multiples
  const getMultiples = (): { [val: number]: number } => {
    const counts: { [val: number]: number } = {};
    for (const v of values) counts[v] = (counts[v] || 0) + 1;
    return counts;
  };

  const flushSuit = getFlushSuit();
  
  // 1. Straight Flush
  if (flushSuit) {
    const flushVals = cards.filter(c => c.suit === flushSuit).map(c => RANK_VALUES[c.rank]);
    const sfHigh = getStraightHigh(flushVals);
    if (sfHigh !== -1) {
      return { 
        rank: HandRank.StraightFlush, 
        score: 80000000000 + sfHigh 
      };
    }
  }

  const multiples = getMultiples();
  const quads: number[] = [];
  const trips: number[] = [];
  const pairs: number[] = [];
  const singles: number[] = [];

  Object.entries(multiples).forEach(([valStr, count]) => {
    const val = parseInt(valStr);
    if (count === 4) quads.push(val);
    else if (count === 3) trips.push(val);
    else if (count === 2) pairs.push(val);
    else singles.push(val);
  });

  quads.sort((a, b) => b - a);
  trips.sort((a, b) => b - a);
  pairs.sort((a, b) => b - a);
  values.sort((a, b) => b - a); // Re-sort for kickers

  // 2. Four of a Kind
  if (quads.length > 0) {
    const k = values.find(v => v !== quads[0]) || 0;
    return {
      rank: HandRank.FourOfAKind,
      score: 70000000000 + quads[0] * 1000000 + k
    };
  }

  // 3. Full House
  if (trips.length > 0 && (trips.length > 1 || pairs.length > 0)) {
    const t = trips[0];
    const p = trips.length > 1 ? trips[1] : pairs[0];
    return {
      rank: HandRank.FullHouse,
      score: 60000000000 + t * 1000000 + p
    };
  }

  // 4. Flush
  if (flushSuit) {
    const flushVals = cards
      .filter(c => c.suit === flushSuit)
      .map(c => RANK_VALUES[c.rank])
      .sort((a, b) => b - a)
      .slice(0, 5);
    
    // Score based on all 5 cards to break ties
    const score = 50000000000 + 
      flushVals[0] * 100000000 + 
      flushVals[1] * 1000000 + 
      flushVals[2] * 10000 + 
      flushVals[3] * 100 + 
      flushVals[4];
      
    return { rank: HandRank.Flush, score };
  }

  // 5. Straight
  const strHigh = getStraightHigh(values);
  if (strHigh !== -1) {
    return {
      rank: HandRank.Straight,
      score: 40000000000 + strHigh
    };
  }

  // 6. Three of a Kind
  if (trips.length > 0) {
    const kickers = values.filter(v => v !== trips[0]).slice(0, 2);
    return {
      rank: HandRank.ThreeOfAKind,
      score: 30000000000 + trips[0] * 1000000 + (kickers[0] || 0) * 1000 + (kickers[1] || 0)
    };
  }

  // 7. Two Pair
  if (pairs.length >= 2) {
    const p1 = pairs[0];
    const p2 = pairs[1];
    const k = values.find(v => v !== p1 && v !== p2) || 0;
    return {
      rank: HandRank.TwoPair,
      score: 20000000000 + p1 * 1000000 + p2 * 1000 + k
    };
  }

  // 8. Pair
  if (pairs.length === 1) {
    const p = pairs[0];
    const kickers = values.filter(v => v !== p).slice(0, 3);
    return {
      rank: HandRank.Pair,
      score: 10000000000 + p * 1000000 + (kickers[0]||0) * 10000 + (kickers[1]||0) * 100 + (kickers[2]||0)
    };
  }

  // 9. High Card
  return {
    rank: HandRank.HighCard,
    score: values[0] * 100000000 + values[1] * 1000000 + values[2] * 10000 + values[3] * 100 + values[4]
  };
};

// --- Simulation ---

export const simulateGame = (
  holeCards: Card[], 
  communityCards: Card[], 
  numOpponents: number = 1,
  iterations = 1000
): SimulationResult => {
  if (holeCards.length !== 2) return { stats: {}, winRate: 0, tieRate: 0 };

  const stats: Record<HandRank, number> = {
    [HandRank.HighCard]: 0,
    [HandRank.Pair]: 0,
    [HandRank.TwoPair]: 0,
    [HandRank.ThreeOfAKind]: 0,
    [HandRank.Straight]: 0,
    [HandRank.Flush]: 0,
    [HandRank.FullHouse]: 0,
    [HandRank.FourOfAKind]: 0,
    [HandRank.StraightFlush]: 0,
  };

  let wins = 0;
  let ties = 0;

  // Build deck
  const usedCards = new Set([...holeCards, ...communityCards].map(getCardId));
  const deck: Card[] = [];
  for (const r of RANKS) {
    for (const s of SUITS) {
      const c = { rank: r, suit: s };
      if (!usedCards.has(getCardId(c))) deck.push(c);
    }
  }

  const cardsToDealBoard = 5 - communityCards.length;
  // If we are simulating opponents, we need multiple runs even if river is dealt
  // unless we know opponent cards (which we don't).
  
  for (let i = 0; i < iterations; i++) {
    // Shuffle
    const currentDeck = [...deck];
    for (let j = currentDeck.length - 1; j > 0; j--) {
      const k = Math.floor(Math.random() * (j + 1));
      [currentDeck[j], currentDeck[k]] = [currentDeck[k], currentDeck[j]];
    }

    let deckIdx = 0;

    // 1. Deal Opponents
    const opponentHands: Card[][] = [];
    for (let op = 0; op < numOpponents; op++) {
      if (deckIdx + 1 < currentDeck.length) {
        opponentHands.push([currentDeck[deckIdx++], currentDeck[deckIdx++]]);
      }
    }

    // 2. Deal Board
    const board = [...communityCards];
    for (let k = 0; k < cardsToDealBoard; k++) {
      if (deckIdx < currentDeck.length) board.push(currentDeck[deckIdx++]);
    }

    // 3. Evaluate User
    const userResult = evaluateHandScore([...holeCards, ...board]);
    stats[userResult.rank]++;

    // 4. Evaluate Opponents & Compare
    let bestOpponentScore = -1;
    for (const opHand of opponentHands) {
      const res = evaluateHandScore([...opHand, ...board]);
      if (res.score > bestOpponentScore) {
        bestOpponentScore = res.score;
      }
    }

    if (userResult.score > bestOpponentScore) {
      wins++;
    } else if (userResult.score === bestOpponentScore) {
      ties++;
    }
  }

  // Format Stats
  const percentages: HandStats = {};
  HAND_RANK_ORDER.forEach(rank => {
    percentages[rank] = parseFloat(((stats[rank] / iterations) * 100).toFixed(1));
  });

  return {
    stats: percentages,
    winRate: parseFloat(((wins / iterations) * 100).toFixed(1)),
    tieRate: parseFloat(((ties / iterations) * 100).toFixed(1))
  };
};

export { parseCard, getCardId };
EOF

# Create services/geminiService.ts
cat > services/geminiService.ts << 'EOF'
import { GoogleGenAI, Type } from "@google/genai";
import { VisionResponse, AdviceResponse, Card, HandStats, PlayerInfo } from '../types';

const getAiClient = () => {
  const apiKey = process.env.API_KEY;
  if (!apiKey) {
    throw new Error("API Key not found");
  }
  return new GoogleGenAI({ apiKey });
};

export const analyzePokerImage = async (base64Image: string): Promise<VisionResponse> => {
  try {
    const ai = getAiClient();
    
    // Clean base64 string if it contains data URI prefix
    const cleanBase64 = base64Image.replace(/^data:image\/(png|jpeg|jpg|webp);base64,/, "");

    const response = await ai.models.generateContent({
      model: 'gemini-2.5-flash',
      contents: {
        parts: [
            {
                inlineData: {
                    mimeType: 'image/jpeg',
                    data: cleanBase64
                }
            },
            {
                text: `Analyze this poker table image.
                1. Identify 'holeCards' (user's cards).
                2. Identify 'communityCards' (center board).
                3. Count 'playerCount': total number of visible players sitting at the table (excluding empty seats).
                4. Read 'potSize': the total pot amount if displayed (e.g. "Pot: 1500"). If not visible, use null.
                5. Identify 'activePlayers': list visible opponents who have cards or are in the hand. For each, try to read their current 'action' (CHECK, BET, RAISE) or 'betAmount' if visible near their avatar.
                
                Return card strings using standard notation: Rank followed by Suit (e.g., "Ah", "10s").
                Suits: h (hearts), d (diamonds), c (clubs), s (spades).
                Ranks: 2-9, 10, J, Q, K, A.
                If no cards are found, return empty arrays.`
            }
        ]
      },
      config: {
        responseMimeType: "application/json",
        responseSchema: {
            type: Type.OBJECT,
            properties: {
                holeCards: {
                    type: Type.ARRAY,
                    items: { type: Type.STRING }
                },
                communityCards: {
                    type: Type.ARRAY,
                    items: { type: Type.STRING }
                },
                playerCount: { type: Type.INTEGER },
                potSize: { type: Type.STRING, nullable: true },
                activePlayers: {
                    type: Type.ARRAY,
                    items: {
                        type: Type.OBJECT,
                        properties: {
                            name: { type: Type.STRING, nullable: true },
                            action: { type: Type.STRING, nullable: true },
                            betAmount: { type: Type.STRING, nullable: true }
                        }
                    }
                }
            },
            required: ["holeCards", "communityCards"]
        }
      }
    });

    const text = response.text;
    if (!text) return { holeCards: [], communityCards: [] };
    
    const result = JSON.parse(text) as VisionResponse;
    return result;

  } catch (error) {
    console.error("Gemini Vision Error:", error);
    // Return empty on error to handle gracefully in UI
    return { holeCards: [], communityCards: [] };
  }
};

export const getPokerAdvice = async (
  holeCards: Card[], 
  communityCards: Card[], 
  stats: HandStats,
  gameState?: { playerCount: number; potSize: string; activePlayers: PlayerInfo[] }
): Promise<AdviceResponse | null> => {
  try {
    const ai = getAiClient();

    const cardToString = (c: Card) => `${c.rank}${c.suit}`;
    const holeStr = holeCards.map(cardToString).join(', ');
    const commStr = communityCards.map(cardToString).join(', ');
    const statsStr = JSON.stringify(stats);
    
    let contextStr = "No additional table info.";
    if (gameState) {
        const playersDesc = gameState.activePlayers.map(p => 
            `${p.name || 'Opponent'}: ${p.action || 'Unknown'} ${p.betAmount ? '(' + p.betAmount + ')' : ''}`
        ).join('; ');
        
        contextStr = `
          Players in hand: ${gameState.playerCount}
          Pot Size: ${gameState.potSize || 'Unknown'}
          Opponent Actions detected: ${playersDesc}
        `;
    }

    const prompt = `
      You are a professional Poker Coach (GTO & Exploitative).
      
      Current Situation:
      Hole Cards: ${holeStr}
      Community Cards: ${commStr}
      Hand Probabilities: ${statsStr}
      Table Context: ${contextStr}

      Task:
      1. Decide the SINGLE best action (FOLD, CALL, RAISE).
      2. Provide 'opponentAnalysis': Analyze if opponents might be bluffing. Look at the board texture and their reported actions. Is the board wet/dry? Does a heavy bet make sense?
      
      Return JSON:
      - action: "FOLD", "CALL", or "RAISE"
      - confidence: number (0-100)
      - reasoning: short punchy text (max 15 words) explaining the move.
      - opponentAnalysis: A short sentence (max 20 words) regarding bluff possibilities or opponent strength.
    `;

    const response = await ai.models.generateContent({
      model: 'gemini-2.5-flash',
      contents: prompt,
      config: {
        responseMimeType: "application/json",
        responseSchema: {
          type: Type.OBJECT,
          properties: {
            action: { type: Type.STRING, enum: ["FOLD", "CALL", "RAISE"] },
            confidence: { type: Type.NUMBER },
            reasoning: { type: Type.STRING },
            opponentAnalysis: { type: Type.STRING }
          },
          required: ["action", "confidence", "reasoning"]
        }
      }
    });

    const text = response.text;
    if (!text) return null;
    return JSON.parse(text) as AdviceResponse;

  } catch (error) {
    console.error("Gemini Advice Error:", error);
    return null;
  }
};
EOF

# Create components/CardDisplay.tsx
cat > components/CardDisplay.tsx << 'EOF'
import React from 'react';
import { Card, Suit } from '../types';
import { SUIT_COLORS, SUIT_ICONS, RANK_VALUES } from '../constants';

interface CardDisplayProps {
  card?: Card;
  onClick?: () => void;
  selected?: boolean;
  emptyLabel?: string;
  size?: 'xs' | 'sm' | 'md' | 'lg';
}

export const CardDisplay: React.FC<CardDisplayProps> = ({ 
  card, 
  onClick, 
  selected = false, 
  emptyLabel = "+",
  size = 'md'
}) => {
  
  const sizeClasses = {
    xs: "w-8 h-12 text-[10px] rounded-sm",
    sm: "w-10 h-14 text-xs rounded-md",
    md: "w-14 h-20 text-sm rounded-md",
    lg: "w-16 h-24 text-base rounded-md"
  };

  if (!card) {
    return (
      <button 
        onClick={onClick}
        className={`${sizeClasses[size]} border-2 border-dashed border-slate-600 flex items-center justify-center text-slate-500 hover:border-slate-400 hover:text-slate-300 transition-colors bg-slate-800/50`}
      >
        {emptyLabel}
      </button>
    );
  }

  const colorClass = SUIT_COLORS[card.suit];
  const icon = SUIT_ICONS[card.suit];

  return (
    <div 
      onClick={onClick}
      className={`
        ${sizeClasses[size]} 
        relative flex flex-col items-center justify-center 
        bg-white shadow-md select-none cursor-pointer
        transform transition-transform hover:-translate-y-1
        ${selected ? 'ring-2 ring-yellow-400' : ''}
      `}
    >
      <div className={`font-bold leading-none ${colorClass} absolute top-0.5 left-0.5`}>
        {card.rank}
      </div>
      <div className={`text-xl ${colorClass}`}>
        {icon}
      </div>
      {/* Hide bottom rank for xs size to reduce clutter */}
      {size !== 'xs' && (
        <div className={`font-bold leading-none ${colorClass} absolute bottom-1 right-1 transform rotate-180`}>
          {card.rank}
        </div>
      )}
    </div>
  );
};
EOF

# Create components/StatsPanel.tsx
cat > components/StatsPanel.tsx << 'EOF'
import React from 'react';
import { HandStats, HandRank } from '../types';
import { HAND_RANK_ORDER } from '../constants';
import { BarChart, Bar, XAxis, YAxis, Tooltip, ResponsiveContainer, Cell } from 'recharts';

interface StatsPanelProps {
  stats: HandStats;
  winRate?: number;
  tieRate?: number;
  loading?: boolean;
  compact?: boolean;
}

export const StatsPanel: React.FC<StatsPanelProps> = ({ stats, winRate, tieRate, loading, compact = false }) => {
  const data = HAND_RANK_ORDER.map(rank => ({
    name: rank,
    prob: stats[rank] || 0
  })).filter(item => item.prob > 0);

  // Sort by probability desc for compact view
  const sortedData = [...data].sort((a, b) => b.prob - a.prob);

  const getColor = (rankName: string) => {
    const index = HAND_RANK_ORDER.indexOf(rankName as HandRank);
    if (index < 2) return '#94a3b8'; // High card, Pair
    if (index < 4) return '#fbbf24'; // Two pair, Trips
    if (index < 6) return '#4ade80'; // Straight, Flush
    return '#60a5fa'; // Full House+
  };

  if (loading) {
    return (
      <div className={`${compact ? 'h-24' : 'h-48'} flex items-center justify-center text-slate-400 animate-pulse text-xs`}>
        Simulating...
      </div>
    );
  }

  if (data.length === 0) {
    return (
      <div className={`${compact ? 'h-24' : 'h-48'} flex items-center justify-center text-slate-500 text-xs text-center px-4`}>
        Waiting for cards...
      </div>
    );
  }

  if (compact) {
    // Top 4 hands only
    const topHands = sortedData.slice(0, 4);
    
    return (
      <div className="w-full bg-slate-800/80 rounded p-2 border border-slate-700">
        {/* Win Rate Header */}
        {winRate !== undefined && (
          <div className="mb-2 pb-2 border-b border-slate-700/50 flex items-center justify-between">
            <div className="flex flex-col">
               <span className="text-[10px] text-slate-400 font-bold uppercase tracking-wider">Equity (Win %)</span>
               <div className="flex items-baseline gap-1">
                 <span className={`text-lg font-bold ${winRate > 50 ? 'text-green-400' : winRate > 30 ? 'text-yellow-400' : 'text-slate-200'}`}>
                    {winRate}%
                 </span>
                 {tieRate !== undefined && tieRate > 0 && (
                   <span className="text-[10px] text-slate-500">(Tie: {tieRate}%)</span>
                 )}
               </div>
            </div>
            
            {/* Simple visual bar for Equity */}
            <div className="w-16 h-16 relative flex items-center justify-center">
                 <svg className="transform -rotate-90 w-full h-full">
                    <circle cx="32" cy="32" r="28" stroke="#1e293b" strokeWidth="4" fill="transparent" />
                    <circle 
                      cx="32" cy="32" r="28" 
                      stroke={winRate > 50 ? '#4ade80' : '#fbbf24'} 
                      strokeWidth="4" 
                      fill="transparent" 
                      strokeDasharray={175.9} 
                      strokeDashoffset={175.9 - (175.9 * winRate) / 100} 
                      className="transition-all duration-500 ease-out"
                    />
                 </svg>
            </div>
          </div>
        )}

        {/* Hand Stats */}
        {topHands.map((item) => (
          <div key={item.name} className="flex items-center gap-2 mb-1.5 last:mb-0">
            <div className="w-24 text-[10px] text-slate-300 truncate text-right font-medium">
              {item.name}
            </div>
            <div className="flex-1 h-2 bg-slate-700 rounded-full overflow-hidden">
              <div 
                className="h-full rounded-full" 
                style={{ width: `${item.prob}%`, backgroundColor: getColor(item.name) }}
              />
            </div>
            <div className="w-8 text-[10px] text-slate-200 font-mono">
              {item.prob.toFixed(0)}%
            </div>
          </div>
        ))}
      </div>
    );
  }

  return (
    <div className="w-full h-64 bg-slate-800/50 rounded-lg p-2 border border-slate-700">
      {/* ... (Existing large chart logic kept for fallback if needed) ... */}
      <h3 className="text-xs font-semibold text-slate-400 uppercase tracking-wider mb-2 text-center">
        Probability Distribution
      </h3>
      <ResponsiveContainer width="100%" height="90%">
        <BarChart layout="vertical" data={data} margin={{ top: 5, right: 30, left: 20, bottom: 5 }}>
          <XAxis type="number" hide domain={[0, 100]} />
          <YAxis 
            type="category" 
            dataKey="name" 
            width={90} 
            tick={{ fill: '#e2e8f0', fontSize: 11 }}
            axisLine={false}
            tickLine={false}
          />
          <Tooltip 
            cursor={{fill: '#334155', opacity: 0.4}}
            contentStyle={{ backgroundColor: '#1e293b', borderColor: '#475569', color: '#f8fafc' }}
            formatter={(value: number) => [`${value}%`, 'Probability']}
          />
          <Bar dataKey="prob" radius={[0, 4, 4, 0]}>
            {data.map((entry, index) => (
              <Cell key={`cell-${index}`} fill={getColor(entry.name)} />
            ))}
          </Bar>
        </BarChart>
      </ResponsiveContainer>
    </div>
  );
};
EOF

# Create App.tsx
cat > App.tsx << 'EOF'
import React, { useState, useEffect, useRef } from 'react';
import { Card, HandStats, AdviceResponse, PlayerInfo } from './types';
import { SUITS, RANKS, SUIT_COLORS, SUIT_ICONS } from './constants';
import { simulateGame, parseCard, getCardId } from './utils/pokerLogic';
import { analyzePokerImage, getPokerAdvice } from './services/geminiService';
import { CardDisplay } from './components/CardDisplay';
import { StatsPanel } from './components/StatsPanel';
import { Trash2, X, Move, Minimize2, Spade, Brain, Monitor, StopCircle, Users, DollarSign, Zap } from 'lucide-react';

export const App: React.FC = () => {
  const [holeCards, setHoleCards] = useState<Card[]>([]);
  const [communityCards, setCommunityCards] = useState<Card[]>([]);
  const [stats, setStats] = useState<HandStats>({});
  const [winRate, setWinRate] = useState<number>(0);
  const [tieRate, setTieRate] = useState<number>(0);
  
  // Game Context State
  const [gameState, setGameState] = useState<{
    playerCount: number;
    potSize: string;
    activePlayers: PlayerInfo[];
  }>({ playerCount: 0, potSize: '', activePlayers: [] });

  // State for AI processing
  const [isSimulating, setIsSimulating] = useState(false);
  const [isAdviceProcessing, setIsAdviceProcessing] = useState(false);
  const [advice, setAdvice] = useState<AdviceResponse | null>(null);
  const [autoAdvice, setAutoAdvice] = useState(true);

  // Live Screen Capture State
  const [isLiveScanning, setIsLiveScanning] = useState(false);
  const videoRef = useRef<HTMLVideoElement>(null);
  const canvasRef = useRef<HTMLCanvasElement>(null);
  const streamRef = useRef<MediaStream | null>(null);
  const isVisionProcessingRef = useRef(false); // Ref for loop access without re-renders
  const intervalRef = useRef<number | null>(null);
  
  // Ref to track the last state we gave advice for to avoid duplicates
  const lastAdviceSignature = useRef<string>('');

  const [selectorTarget, setSelectorTarget] = useState<'hole' | 'community' | null>(null);
  
  // Widget State
  const [isCollapsed, setIsCollapsed] = useState(false);
  const [position, setPosition] = useState({ x: 20, y: 100 });
  const [isDragging, setIsDragging] = useState(false);
  const dragStartRef = useRef<{x: number, y: number} | null>(null);

  // --- Simulation & Auto-Advice Effect ---
  useEffect(() => {
    if (holeCards.length === 2) {
      setIsSimulating(true);
      
      const timer = setTimeout(async () => {
        // 1. Calculate Stats (Simulation)
        const numOpponents = Math.max(1, (gameState.playerCount || 0) - 1);
        const result = simulateGame(holeCards, communityCards, numOpponents, 2000);
        
        setStats(result.stats);
        setWinRate(result.winRate);
        setTieRate(result.tieRate);
        setIsSimulating(false);

        // 2. Auto-Advice Trigger
        if (autoAdvice) {
          const sig = generateStateSignature(holeCards, communityCards, gameState.playerCount);
          // Only trigger if state is different from last advice AND we aren't already processing
          if (sig !== lastAdviceSignature.current && !isAdviceProcessing) {
             // We pass the FRESH result stats here, because 'stats' state won't be updated in this closure yet
             await triggerAdvice(holeCards, communityCards, result.stats, gameState, sig);
          }
        }
      }, 50);
      return () => clearTimeout(timer);
    } else {
      setStats({});
      setWinRate(0);
      setTieRate(0);
      setAdvice(null); // Clear advice if hand is invalid/cleared
      lastAdviceSignature.current = '';
    }
  }, [holeCards, communityCards, gameState.playerCount, autoAdvice]); // Dependencies

  const generateStateSignature = (hole: Card[], comm: Card[], players: number) => {
    const hStr = hole.map(getCardId).sort().join('-');
    const cStr = comm.map(getCardId).sort().join('-');
    return `${hStr}|${cStr}|${players}`;
  };

  const triggerAdvice = async (
    currentHole: Card[], 
    currentComm: Card[], 
    currentStats: HandStats, 
    currentGameState: any,
    signature: string
  ) => {
    setIsAdviceProcessing(true);
    lastAdviceSignature.current = signature; // Mark as in-progress/done for this state
    
    const result = await getPokerAdvice(currentHole, currentComm, currentStats, currentGameState);
    
    // Only update if the result is valid
    if (result) {
      setAdvice(result);
    }
    setIsAdviceProcessing(false);
  };

  // --- Live OCR Logic (Screen Capture) ---
  const toggleLiveScanning = async () => {
    if (isLiveScanning) {
      stopLiveScanning();
    } else {
      await startLiveScanning();
    }
  };

  const startLiveScanning = async () => {
    if (!navigator.mediaDevices || typeof navigator.mediaDevices.getDisplayMedia !== 'function') {
      alert("Screen recording is not supported in this environment.");
      return;
    }

    try {
      const stream = await navigator.mediaDevices.getDisplayMedia({ 
        video: { displaySurface: 'monitor' },
        audio: false
      });
      
      stream.getVideoTracks()[0].onended = () => stopLiveScanning();

      if (videoRef.current) {
        videoRef.current.srcObject = stream;
        videoRef.current.play();
      }
      
      streamRef.current = stream;
      setIsLiveScanning(true);
      
      // OPTIMIZATION: Check every 200ms (5 FPS target)
      intervalRef.current = window.setInterval(captureAndAnalyzeFrame, 200);

    } catch (err) {
      console.error("Screen capture failed:", err);
      setIsLiveScanning(false);
    }
  };

  const stopLiveScanning = () => {
    if (streamRef.current) {
      streamRef.current.getTracks().forEach(track => track.stop());
      streamRef.current = null;
    }
    if (intervalRef.current) {
      clearInterval(intervalRef.current);
      intervalRef.current = null;
    }
    if (videoRef.current) videoRef.current.srcObject = null;
    setIsLiveScanning(false);
    isVisionProcessingRef.current = false;
  };

  const captureAndAnalyzeFrame = async () => {
    if (isVisionProcessingRef.current || !videoRef.current || !canvasRef.current) return;
    
    // Set flag to prevent overlapping calls, but DO NOT trigger a React state update here
    // to avoid re-rendering the whole App component every 200ms.
    isVisionProcessingRef.current = true;

    try {
      const video = videoRef.current;
      const canvas = canvasRef.current;
      
      const MAX_WIDTH = 640;
      let targetWidth = video.videoWidth;
      let targetHeight = video.videoHeight;
      
      if (targetWidth > MAX_WIDTH) {
        const scale = MAX_WIDTH / targetWidth;
        targetWidth = MAX_WIDTH;
        targetHeight = targetHeight * scale;
      }

      canvas.width = targetWidth;
      canvas.height = targetHeight;
      
      const ctx = canvas.getContext('2d', { alpha: false });
      if (!ctx) return;

      ctx.drawImage(video, 0, 0, canvas.width, canvas.height);
      const base64data = canvas.toDataURL('image/jpeg', 0.5);
      
      const visionData = await analyzePokerImage(base64data);
      
      setGameState({
        playerCount: visionData.playerCount || 0,
        potSize: visionData.potSize || '',
        activePlayers: visionData.activePlayers || []
      });

      const newHole = visionData.holeCards.map(parseCard).filter((c): c is Card => c !== null).slice(0, 2);
      const newCommunity = visionData.communityCards.map(parseCard).filter((c): c is Card => c !== null).slice(0, 5);

      setHoleCards(prevHole => {
        const getHandSig = (cards: Card[]) => cards.map(getCardId).sort().join(',');
        const holeChanged = newHole.length === 2 && getHandSig(prevHole) !== getHandSig(newHole);

        if (holeChanged) {
           setCommunityCards(newCommunity);
           return newHole;
        }
        return prevHole;
      });

      setCommunityCards(prevComm => {
         if (newCommunity.length === 0) return prevComm;
         const prevIds = new Set(prevComm.map(getCardId));
         const intersectionCount = newCommunity.filter(c => prevIds.has(getCardId(c))).length;

         if (intersectionCount > 0 || prevComm.length === 0) {
            const toAdd = newCommunity.filter(c => !prevIds.has(getCardId(c)));
            if (toAdd.length === 0) return prevComm;
            return [...prevComm, ...toAdd].slice(0, 5);
         }
         if (newCommunity.length >= 3) return newCommunity;
         return prevComm;
      });

    } catch (e) {
      console.error("Frame analysis failed", e);
    } finally {
      isVisionProcessingRef.current = false;
    }
  };

  // --- Card Management ---
  const addCard = (card: Card) => {
    if (selectorTarget === 'hole') {
      if (holeCards.length < 2) {
        setHoleCards([...holeCards, card]);
        if (holeCards.length === 1) setSelectorTarget(null);
      }
    } else if (selectorTarget === 'community') {
      if (communityCards.length < 5) setCommunityCards([...communityCards, card]);
    }
  };

  const removeHoleCard = (index: number) => {
    const newCards = [...holeCards];
    newCards.splice(index, 1);
    setHoleCards(newCards);
  };

  const removeCommunityCard = (index: number) => {
    const newCards = [...communityCards];
    newCards.splice(index, 1);
    setCommunityCards(newCards);
  };

  const clearAll = () => {
    setHoleCards([]);
    setCommunityCards([]);
    setStats({});
    setWinRate(0);
    setTieRate(0);
    setAdvice(null);
    setGameState({ playerCount: 0, potSize: '', activePlayers: [] });
    lastAdviceSignature.current = '';
  };

  const isCardSelected = (card: Card) => {
    const id = getCardId(card);
    return holeCards.some(c => getCardId(c) === id) || communityCards.some(c => getCardId(c) === id);
  };

  // --- UI Handlers ---
  const handlePointerDown = (e: React.PointerEvent) => {
    if ((e.target as HTMLElement).closest('.drag-handle')) {
      setIsDragging(true);
      dragStartRef.current = { x: e.clientX - position.x, y: e.clientY - position.y };
      (e.target as HTMLElement).setPointerCapture(e.pointerId);
    }
  };

  const handlePointerMove = (e: React.PointerEvent) => {
    if (isDragging && dragStartRef.current) {
      const newX = e.clientX - dragStartRef.current.x;
      const newY = e.clientY - dragStartRef.current.y;
      setPosition({ 
        x: Math.max(-100, Math.min(window.innerWidth - 50, newX)), 
        y: Math.max(-50, Math.min(window.innerHeight - 50, newY)) 
      });
    }
  };

  const handlePointerUp = (e: React.PointerEvent) => {
    setIsDragging(false);
    dragStartRef.current = null;
  };

  if (isCollapsed) {
    return (
      <div 
        className="fixed z-50 touch-none"
        style={{ left: position.x, top: position.y }}
        onPointerDown={handlePointerDown} onPointerMove={handlePointerMove} onPointerUp={handlePointerUp}
      >
        <button onClick={() => setIsCollapsed(false)} className="drag-handle w-14 h-14 bg-indigo-600 rounded-full shadow-2xl flex items-center justify-center border-2 border-slate-700 hover:scale-110 transition-transform cursor-move">
          <Spade className="w-8 h-8 text-white fill-current" />
        </button>
      </div>
    );
  }

  return (
    <>
      <video ref={videoRef} className="hidden" playsInline muted></video>
      <canvas ref={canvasRef} className="hidden"></canvas>

      <div 
        className="fixed z-50 touch-none flex flex-col w-[300px] bg-slate-900/95 backdrop-blur-md rounded-2xl border border-slate-700 shadow-2xl overflow-hidden font-sans"
        style={{ left: position.x, top: position.y }}
      >
        <div 
          className="drag-handle h-8 bg-slate-800 flex items-center justify-between px-3 cursor-move border-b border-slate-700 select-none"
          onPointerDown={handlePointerDown} onPointerMove={handlePointerMove} onPointerUp={handlePointerUp}
        >
          <div className="flex items-center gap-2">
            <Move className="w-3 h-3 text-slate-500" />
            <span className="text-xs font-bold text-slate-300">POKER ANALYST</span>
            {isLiveScanning && (
              <span className="flex h-2 w-2 ml-1">
                <span className="animate-ping absolute inline-flex h-2 w-2 rounded-full bg-red-400 opacity-75"></span>
                <span className="relative inline-flex rounded-full h-2 w-2 bg-red-500"></span>
              </span>
            )}
          </div>
          <button onClick={() => setIsCollapsed(true)} className="text-slate-400 hover:text-white">
            <Minimize2 className="w-4 h-4" />
          </button>
        </div>

        <div className="p-3 flex flex-col gap-3">
          <div className="flex justify-between items-start">
            <div className="flex gap-2">
              {[0, 1].map(i => (
                <CardDisplay 
                  key={`hole-${i}`} card={holeCards[i]} size="xs"
                  onClick={() => holeCards[i] ? removeHoleCard(i) : setSelectorTarget('hole')}
                  emptyLabel={selectorTarget === 'hole' ? '?' : '+'}
                  selected={selectorTarget === 'hole' && !holeCards[i]}
                />
              ))}
            </div>
            <div className="flex flex-col gap-2">
              <button onClick={toggleLiveScanning} className={`flex items-center justify-center w-8 h-8 rounded text-white shadow-lg transition-colors ${isLiveScanning ? 'bg-red-500 hover:bg-red-600' : 'bg-indigo-600 hover:bg-indigo-500'}`} title={isLiveScanning ? "Stop Auto-Read" : "Start Auto-Read"}>
                 {isLiveScanning ? <StopCircle className="w-4 h-4" /> : <Monitor className="w-4 h-4" />}
              </button>
              
              <button 
                onClick={() => setAutoAdvice(!autoAdvice)}
                className={`flex items-center justify-center w-8 h-8 rounded text-white shadow-lg transition-colors ${autoAdvice ? 'bg-fuchsia-600 hover:bg-fuchsia-500' : 'bg-slate-700 text-slate-400'}`}
                title={autoAdvice ? "Auto-Advice ON" : "Auto-Advice OFF"}
              >
                 <Zap className={`w-4 h-4 ${autoAdvice ? 'fill-current' : ''}`} />
              </button>
              
              <button onClick={clearAll} className="flex items-center justify-center w-8 h-8 rounded bg-slate-700 text-red-400 border border-slate-600 hover:bg-slate-600">
                <Trash2 className="w-4 h-4" />
              </button>
            </div>
          </div>

          {(gameState.playerCount > 0 || gameState.potSize) && (
              <div className="flex gap-4 px-1 py-1 bg-slate-800/50 rounded border border-slate-700/50">
                  {gameState.playerCount > 0 && (
                      <div className="flex items-center gap-1.5 text-slate-400">
                          <Users className="w-3 h-3" />
                          <span className="text-[10px] font-mono">{gameState.playerCount} Players</span>
                      </div>
                  )}
                  {gameState.potSize && (
                      <div className="flex items-center gap-1.5 text-green-400">
                          <DollarSign className="w-3 h-3" />
                          <span className="text-[10px] font-mono font-bold">Pot: {gameState.potSize}</span>
                      </div>
                  )}
              </div>
          )}

          <div>
             <div className="flex justify-between items-center mb-1">
                <span className="text-[10px] text-slate-500 font-semibold">COMMUNITY</span>
             </div>
             <div className="flex gap-1.5 justify-between">
                {[0, 1, 2, 3, 4].map(i => (
                  <CardDisplay 
                    key={`comm-${i}`} card={communityCards[i]} size="xs"
                    onClick={() => communityCards[i] ? removeCommunityCard(i) : setSelectorTarget('community')}
                    emptyLabel={selectorTarget === 'community' ? '?' : '+'}
                    selected={selectorTarget === 'community' && !communityCards[i]}
                  />
                ))}
             </div>
          </div>

          <div className="mt-1">
            <StatsPanel stats={stats} winRate={winRate} tieRate={tieRate} loading={isSimulating} compact={true} />
          </div>

          {/* Advice Panel */}
          {(advice || isAdviceProcessing) && (
             <div className="mt-1 p-3 bg-slate-800 rounded border border-slate-600 shadow-sm animate-in slide-in-from-top-2 relative min-h-[80px]">
                {isAdviceProcessing && !advice ? (
                    <div className="absolute inset-0 flex items-center justify-center bg-slate-800/80 backdrop-blur-sm z-10 rounded">
                        <div className="flex items-center gap-2 text-fuchsia-400">
                            <Brain className="w-4 h-4 animate-bounce" />
                            <span className="text-xs font-mono animate-pulse">Analyzing...</span>
                        </div>
                    </div>
                ) : advice ? (
                    <>
                        <div className="flex justify-between items-baseline mb-1 pb-1 border-b border-slate-700">
                          <span className={`text-lg font-bold tracking-wider uppercase ${advice.action === 'FOLD' ? 'text-red-400' : advice.action === 'RAISE' ? 'text-green-400' : 'text-yellow-400'}`}>
                            {advice.action}
                          </span>
                          <span className="text-[10px] text-slate-400 font-mono">CONF: {advice.confidence}%</span>
                        </div>
                        <div className="pt-2 flex flex-col gap-2">
                           <p className="text-xs text-slate-300 leading-snug">{advice.reasoning}</p>
                           {advice.opponentAnalysis && (
                               <div className="p-2 bg-slate-900/50 rounded border border-slate-700/50">
                                   <p className="text-[10px] text-yellow-500/90 font-medium uppercase tracking-tight mb-0.5">Opponent Analysis</p>
                                   <p className="text-xs text-slate-400 italic leading-snug">"{advice.opponentAnalysis}"</p>
                               </div>
                           )}
                        </div>
                    </>
                ) : null}
             </div>
          )}
        </div>
      </div>

      {selectorTarget && (
        <div className="fixed inset-0 z-[100] bg-slate-900/80 backdrop-blur-sm flex items-center justify-center animate-in fade-in duration-200">
           <div className="bg-slate-900 border border-slate-700 rounded-xl shadow-2xl w-[90%] max-w-sm max-h-[80vh] flex flex-col overflow-hidden">
              <div className="p-3 border-b border-slate-800 flex justify-between items-center bg-slate-800">
                <h3 className="text-sm font-bold text-white">Select Card</h3>
                <button onClick={() => setSelectorTarget(null)} className="text-slate-400 hover:text-white">
                  <X className="w-5 h-5" />
                </button>
              </div>
              <div className="flex-1 overflow-y-auto p-4 space-y-4">
                {SUITS.map(suit => (
                  <div key={suit} className="flex gap-2 justify-center flex-wrap">
                    {RANKS.map(rank => {
                      const card = { rank, suit };
                      const disabled = isCardSelected(card);
                      return (
                        <button
                          key={`${rank}${suit}`}
                          disabled={disabled}
                          onClick={() => addCard(card)}
                          className={`
                            w-8 h-12 rounded flex flex-col items-center justify-center border
                            ${disabled 
                              ? 'opacity-20 border-slate-800 bg-slate-900' 
                              : 'bg-white border-slate-200 hover:scale-110 shadow-sm'
                            }
                          `}
                        >
                          <span className={`text-[10px] font-bold leading-none ${SUIT_COLORS[suit]}`}>{rank}</span>
                          <span className={`text-sm leading-none ${SUIT_COLORS[suit]}`}>{SUIT_ICONS[suit]}</span>
                        </button>
                      );
                    })}
                  </div>
                ))}
              </div>
           </div>
        </div>
      )}
    </>
  );
};
EOF

# Create manifest.json
cat > manifest.json << 'EOF'
{
  "name": "Pocket Poker Analyst",
  "short_name": "PokerHUD",
  "id": "/",
  "start_url": "/",
  "display": "standalone",
  "background_color": "#0f172a",
  "theme_color": "#0f172a",
  "orientation": "portrait",
  "categories": ["games", "utilities"],
  "icons": [
    {
      "src": "icon.svg",
      "sizes": "any",
      "type": "image/svg+xml",
      "purpose": "any maskable"
    }
  ]
}
EOF

# Create icon.svg
cat > icon.svg << 'EOF'
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 512 512">
  <rect width="512" height="512" rx="100" fill="#0f172a"/>
  <path d="M256 80c0 0-160 90-160 215 0 70 55 125 125 125 35 0 70-20 85-50 15 30 50 50 85 50 70 0 125-55 125-125C416 170 256 80 256 80z" fill="#9333ea" stroke="#e2e8f0" stroke-width="15" stroke-linejoin="round"/>
  <path d="M256 420v80" stroke="#e2e8f0" stroke-width="20" stroke-linecap="round"/>
</svg>
EOF

# Create sw.js
cat > sw.js << 'EOF'
// Basic Service Worker to satisfy PWA installation criteria
self.addEventListener('install', (event) => {
  self.skipWaiting();
});

self.addEventListener('activate', (event) => {
  event.waitUntil(self.clients.claim());
});

self.addEventListener('fetch', (event) => {
  // Basic pass-through fetch
  event.respondWith(fetch(event.request));
});
EOF

# Create package.json
cat > package.json << 'EOF'
{
  "name": "pocket-poker-analyst",
  "version": "1.0.0",
  "type": "module",
  "scripts": {
    "dev": "vite",
    "build": "vite build",
    "preview": "vite preview"
  },
  "dependencies": {
    "@google/genai": "^1.33.0",
    "lucide-react": "^0.561.0",
    "react": "^19.2.3",
    "react-dom": "^19.2.3",
    "recharts": "^3.6.0"
  },
  "devDependencies": {
    "@types/react": "^19.2.3",
    "@types/react-dom": "^19.2.3",
    "@vitejs/plugin-react": "^4.2.1",
    "typescript": "^5.4.2",
    "vite": "^5.1.6"
  }
}
EOF

# Create vite.config.ts
cat > vite.config.ts << 'EOF'
import { defineConfig, loadEnv } from 'vite';
import react from '@vitejs/plugin-react';

export default defineConfig(({ mode }) => {
  // Load env file based on `mode` in the current working directory.
  // Set the third parameter to '' to load all env regardless of the `VITE_` prefix.
  const env = loadEnv(mode, (process as any).cwd(), '');

  return {
    plugins: [react()],
    build: {
      outDir: 'dist',
    },
    define: {
      // This replaces 'process.env.API_KEY' in your code with the actual key string during build
      'process.env.API_KEY': JSON.stringify(env.API_KEY),
    },
    server: {
      host: true
    }
  };
});
EOF

# Create tsconfig.json
cat > tsconfig.json << 'EOF'
{
  "compilerOptions": {
    "target": "ES2020",
    "useDefineForClassFields": true,
    "lib": ["ES2020", "DOM", "DOM.Iterable"],
    "module": "ESNext",
    "skipLibCheck": true,
    "moduleResolution": "bundler",
    "allowImportingTsExtensions": true,
    "resolveJsonModule": true,
    "isolatedModules": true,
    "noEmit": true,
    "jsx": "react-jsx",
    "strict": true,
    "noUnusedLocals": false,
    "noUnusedParameters": false,
    "noFallthroughCasesInSwitch": true
  },
  "include": ["**/*.ts", "**/*.tsx"]
}
EOF