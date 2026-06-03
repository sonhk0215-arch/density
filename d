import React, { useState, useEffect, useRef } from 'react';
import './App.css'; // 기존 스타일이 있다면 유지되거나 App.css를 비워두셔도 됩니다.

// ========== 1. 전국구 시·도 및 시·군 데이터셋 ==========
const REGIONS_DATA = {
  // --- 주요 도 및 특별시·특별자치시 영역 ---
  "경기도":          {pop: 13680000, area: 10199.1, density: 1341,  type: "prov", baseId: "r_gyeonggi"},
  "강원특별자치도":   {pop: 1520000,  area: 16830.3, density: 90,    type: "prov", baseId: "r_gangwon"},
  "충청북도":        {pop: 1590000,  area: 7407.7,  density: 215,   type: "prov", baseId: "r_chungbuk"},
  "충청남도":        {pop: 2140000,  area: 8247.7,  density: 259,   type: "prov", baseId: "r_chungnam"},
  "전북특별자치도":   {pop: 1740000,  area: 8072.2,  density: 216,   type: "prov", baseId: "r_jeonbuk"},
  "전라남도":        {pop: 1790000,  area: 12361.3, density: 145,   type: "prov", baseId: "r_jeonnam"},
  "경상북도":        {pop: 2540000,  area: 18423.5, density: 138,   type: "prov", baseId: "r_gyeongbuk"},
  "경상남도":        {pop: 3230000,  area: 10541.6, density: 306,   type: "prov", baseId: "r_gyeongnam"},
  "제주특별자치도":   {pop: 670000,   area: 1850.3,  density: 362,   type: "prov", baseId: "r_jeju"},
  "서울특별시":      {pop: 9350000,  area: 605.2,   density: 15449, type: "prov", baseId: "r_seoul"},
  "인천광역시":      {pop: 3010000,  area: 1067.1,  density: 2821,  type: "prov", baseId: "r_incheon"},
  "대전광역시":      {pop: 1440000,  area: 539.7,   density: 2668,  type: "prov", baseId: "r_daejeon"},
  "세종특별자치시":   {pop: 390000,   area: 464.9,   density: 839,   type: "prov", baseId: "r_sejong"},
  "광주광역시":      {pop: 1410000,  area: 501.2,   density: 2813,  type: "prov", baseId: "r_gwangju"},
  "대구광역시":      {pop: 2360000,  area: 1499.5,  density: 1574,  type: "prov", baseId: "r_daegu"},
  "울산광역시":      {pop: 1100000,  area: 1063.2,  density: 1035,  type: "prov", baseId: "r_ulsan"},
  "부산광역시":      {pop: 3280000,  area: 771.3,   density: 4252,  type: "prov", baseId: "r_busan"},

  // --- 도 소속 상세 시·군 단위 데이터 (아이들과 새로운 지역을 여기에 한 줄씩 추가해가며 공부할 수 있습니다!) ---
  "경기도 수원시":    {pop: 1190000,  area: 121.1,  density: 9826,  type: "city", baseId: "r_gyeonggi",  cx: 160, cy: 155},
  "경기도 고양시":    {pop: 1075000,  area: 268.1,  density: 4009,  type: "city", baseId: "r_gyeonggi",  cx: 148, cy: 75},
  "경기도 성남시":    {pop: 920000,   area: 141.7,  density: 6492,  type: "city", baseId: "r_gyeonggi",  cx: 182, cy: 135},
  "경기도 연천군":    {pop: 41000,    area: 676.3,  density: 60,    type: "city", baseId: "r_gyeonggi",  cx: 165, cy: 45},
  "강원 원주시":      {pop: 360000,   area: 867.6,  density: 414,   type: "city", baseId: "r_gangwon",   cx: 240, cy: 150},
  "강원 춘천시":      {pop: 286000,   area: 1116.4, density: 256,   type: "city", baseId: "r_gangwon",   cx: 220, cy: 75},
  "강원 인제군":      {pop: 32000,    area: 1645.2, density: 19,    type: "city", baseId: "r_gangwon",   cx: 255, cy: 60},
  "충북 청주시":      {pop: 850000,   area: 940.8,  density: 903,   type: "city", baseId: "r_chungbuk",  cx: 215, cy: 235},
  "충북 괴산군":      {pop: 37000,    area: 842.1,  density: 43,    type: "city", baseId: "r_chungbuk",  cx: 245, cy: 245},
  "충남 천안시":      {pop: 658000,   area: 636.2,  density: 1034,  type: "city", baseId: "r_chungnam",  cx: 170, cy: 205},
  "충남 청양군":      {pop: 30000,    area: 479.2,  density: 62,    type: "city", baseId: "r_chungnam",  cx: 125, cy: 255},
  "전북 전주시":      {pop: 650000,   area: 206.1,  density: 3153,  type: "city", baseId: "r_jeonbuk",   cx: 155, cy: 315},
  "전북 진안군":      {pop: 24000,    area: 789.1,  density: 30,    type: "city", baseId: "r_jeonbuk",   cx: 185, cy: 325},
  "전남 목포시":      {pop: 215000,   area: 51.6,   density: 4166,  type: "city", baseId: "r_jeonnam",   cx: 100, cy: 425},
  "전남 완도군":      {pop: 46000,    area: 578.1,  density: 79,    type: "city", baseId: "r_jeonnam",   cx: 135, cy: 465},
  "경북 포항시":      {pop: 495000,   area: 1130.8, density: 437,   type: "city", baseId: "r_gyeongbuk", cx: 345, cy: 290},
  "경북 의성군":      {pop: 49000,    area: 1174.9, density: 41,    type: "city", baseId: "r_gyeongbuk", cx: 290, cy: 275},
  "경남 창원시":      {pop: 1010000,  area: 748.1,  density: 1350,  type: "city", baseId: "r_gyeongnam", cx: 295, cy: 395},
  "경남 함양군":      {pop: 37000,    area: 725.5,  density: 51,    type: "city", baseId: "r_gyeongnam", cx: 245, cy: 375}
};

export default function App() {
  // 상태 관리 정의 (React Hooks)
  const [score, setScore] = useState(0);
  const [combo, setCombo] = useState(0);
  const [lives, setLives] = useState(3);
  const [highScore, setHighScore] = useState(() => Number(localStorage.getItem('density_highscore')) || 0);
  const [currentRound, setCurrentRound] = useState({ a: '', b: '' });
  const [showDensity, setShowDensity] = useState(false);
  const [isLocked, setIsLocked] = useState(false);
  const [comboText, setComboText] = useState('');
  const [particles, setParticles] = useState([]);

  const canvasRef = useRef(null);
  const audioCtxRef = useRef(null);

  // 초기 라운드 시작 및 오디오 컨텍스트 준비
  useEffect(() => {
    generateNewRound();
  }, []);

  // 최고 점수 실시간 연동
  useEffect(() => {
    if (score > highScore) {
      setHighScore(score);
      localStorage.setItem('density_highscore', score);
    }
  }, [score, highScore]);

  // 폭죽 캔버스 애니메이션 루프
  useEffect(() => {
    const canvas = canvasRef.current;
    if (!canvas) return;
    const ctx = canvas.getContext('2d');
    canvas.width = window.innerWidth;
    canvas.height = window.innerHeight;

    let animationId;
    const render = () => {
      ctx.clearRect(0, 0, canvas.width, canvas.height);
      setParticles((prev) => {
        const active = prev.filter(p => p.life > 0);
        active.forEach(p => {
          p.x += p.vx; p.y += p.vy; p.vy += 0.08; p.life -= p.decay;
          ctx.globalAlpha = p.life;
          ctx.fillStyle = p.color;
          ctx.beginPath(); ctx.arc(p.x, p.y, 2.5, 0, Math.PI * 2); ctx.fill();
        });
        return active;
      });
      animationId = requestAnimationFrame(render);
    };
    render();
    return () => cancelAnimationFrame(animationId);
  }, []);

  // Web Audio API 사운드 기믹
  const playTone = (freq, duration, type = 'sine', volume = 0.15) => {
    if (!audioCtxRef.current) {
      audioCtxRef.current = new (window.AudioContext || window.webkitAudioContext)();
    }
    const ctx = audioCtxRef.current;
    const osc = ctx.createOscillator();
    const gain = ctx.createGain();
    osc.connect(gain); gain.connect(ctx.destination);
    osc.frequency.value = freq; osc.type = type;
    gain.gain.setValueAtTime(volume, ctx.currentTime);
    gain.gain.exponentialRampToValueAtTime(0.001, ctx.currentTime + duration);
    osc.start(); osc.stop(ctx.currentTime + duration);
  };

  const createFirework = (x, y) => {
    const newParticles = [];
    for (let i = 0; i < 20; i++) {
      const angle = Math.PI * 2 * Math.random();
      const speed = 2 + Math.random() * 3;
      newParticles.push({
        x, y, vx: Math.cos(angle) * speed, vy: Math.sin(angle) * speed,
        life: 1.0, decay: 0.02 + Math.random() * 0.02,
        color: ['#ff00c8', '#00ffff', '#ffff00'][Math.floor(Math.random() * 3)]
      });
    }
    setParticles(prev => [...prev, ...newParticles]);
  };

  const generateNewRound = () => {
    const keys = Object.keys(REGIONS_DATA);
    let i = Math.floor(Math.random() * keys.length);
    let j = Math.floor(Math.random() * keys.length);
    while (j === i) j = Math.floor(Math.random() * keys.length);
    
    setCurrentRound({ a: keys[i], b: keys[j] });
    setShowDensity(false);
    setIsLocked(false);
  };

  const handleChoose = (pick) => {
    if (isLocked || lives <= 0) return;
    setIsLocked(true);
    setShowDensity(true);

    const dA = REGIONS_DATA[currentRound.a]?.density || 0;
    const dB = REGIONS_DATA[currentRound.b]?.density || 0;
    const correct = dA > dB ? 'a' : 'b';

    if (pick === correct) {
      const newCombo = combo + 1;
      setCombo(newCombo);
      setScore(prev => prev + 10 + (newCombo - 1) * 2);
      playTone(523, 0.15, 'sine', 0.2);
      setTimeout(() => playTone(659, 0.15, 'sine', 0.2), 80);
      setTimeout(() => playTone(784, 0.25, 'sine', 0.2), 160);

      if (newCombo >= 2) {
        createFirework(window.innerWidth / 2, window.innerHeight * 0.4);
        setComboText(`${newCombo} 콤보 연속!`);
        setTimeout(() => setComboText(''), 1200);
      }
    } else {
      setCombo(0);
      setLives(prev => prev - 1);
      playTone(280, 0.15, 'sawtooth', 0.15);
      setTimeout(() => playTone(180, 0.2, 'sawtooth', 0.15), 100);
    }

    setTimeout(() => {
      if (lives > 1 || (pick === correct)) {
        generateNewRound();
      }
    }, 1800);
  };

  const handleRestart = () => {
    setScore(0);
    setCombo(0);
    setLives(3);
    generateNewRound();
  };

  const dataA = REGIONS_DATA[currentRound.a] || {};
  const dataB = REGIONS_DATA[currentRound.b] || {};

  // 지도 클래스 바인딩 연산
  const getPathClass = (id) => {
    let cls = "region-path";
    if (dataA.baseId === id) cls += " highlight-a";
    if (dataB.baseId === id) cls += " highlight-b";
    return cls;
  };

  return (
    <div className="game-container">
      <canvas ref={canvasRef} id="fireworks" />
      {comboText && <div className="combo-text show">{comboText}</div>}
      
      <h1>인구밀도 탐정단</h1>
      <div className="subtitle">통합 8도 맵 영역 배칭 및 상세 시·군 핀포인트 모드</div>
      
      <div className="info-bar">
        <span>점수: {score}</span>
        <span>콤보: x{combo}</span>
        <span>생명: {'♥'.repeat(Math.max(0, lives)) + '♡'.repeat(Math.max(0, 3 - lives))}</span>
        <span className="high-score">최고 점수: {highScore.toLocaleString()}</span>
      </div>
      
      <div className="game-area">
        <div className="map-box">
          <svg viewBox="0 0 400 550" xmlns="http://www.w3.org/2000/svg">
            <path id="r_gangwon" className={getPathClass("r_gangwon")} d="M 185,25 C 220,20 260,40 300,50 C 320,65 330,80 345,115 C 348,135 342,160 338,180 L 255,190 L 250,150 L 225,145 L 188,110 L 195,55 Z"/>
            <path id="r_gyeonggi" className={getPathClass("r_gyeonggi")} d="M 115,40 C 135,35 160,30 185,25 L 195,55 L 188,110 L 225,145 L 250,150 L 245,178 L 220,185 L 210,210 L 155,212 L 140,195 L 115,190 C 110,180 120,170 125,160 L 125,135 L 100,122 C 95,90 105,70 115,40 Z"/>
            <path id="r_seoul" className={getPathClass("r_seoul")} d="M 150,112 C 160,110 170,110 175,112 C 178,120 176,128 172,132 C 162,134 152,132 148,125 C 146,118 148,114 150,112 Z"/>
            <path id="r_incheon" className={getPathClass("r_incheon")} d="M 100,122 L 125,135 L 125,160 C 118,165 105,170 95,165 C 80,155 85,135 100,122 Z"/>
            <path id="r_chungbuk" className={getPathClass("r_chungbuk")} d="M 220,185 L 245,178 L 255,190 L 285,248 L 245,280 L 222,295 L 190,265 L 195,225 L 210,210 Z"/>
            <path id="r_chungnam" className={getPathClass("r_chungnam")} d="M 115,190 L 140,195 L 155,212 L 195,225 L 190,265 L 150,295 C 125,300 110,290 92,282 C 75,270 80,245 100,230 C 95,215 105,200 115,190 Z"/>
            <path id="r_daejeon" className={getPathClass("r_daejeon")} d="M 175,258 C 185,255 195,255 200,262 C 202,270 198,278 190,280 C 180,280 175,272 175,258 Z"/>
            <path id="r_sejong" className={getPathClass("r_sejong")} d="M 165,224 C 175,222 185,222 188,230 C 188,238 180,242 172,242 C 165,238 162,232 165,224 Z"/>
            <path id="r_gyeongbuk" className={getPathClass("r_gyeongbuk")} d="M 260,190 L 338,180 C 342,210 355,240 365,280 C 372,310 360,340 352,365 L 295,365 L 285,315 L 222,295 L 245,280 L 285,248 Z"/>
            <path id="r_daegu" className={getPathClass("r_daegu")} d="M 288,312 C 302,308 318,308 322,318 C 325,328 318,338 305,340 C 292,338 285,325 288,312 Z"/>
            <path id="r_jeonbuk" className={getPathClass("r_jeonbuk")} d="M 92,282 L 150,295 L 222,295 L 235,355 L 175,360 L 105,355 C 95,335 90,305 92,282 Z"/>
            <path id="r_gyeongnam" className={getPathClass("r_gyeongnam")} d="M 235,355 L 285,315 L 295,365 L 352,365 C 348,390 345,410 338,435 L 295,440 L 225,432 Z"/>
            <path id="r_ulsan" className={getPathClass("r_ulsan")} d="M 342,352 C 358,352 368,362 365,378 C 355,385 342,382 338,370 C 335,358 338,352 342,352 Z"/>
            <path id="r_busan" className={getPathClass("r_busan")} d="M 318,415 C 332,412 345,415 348,425 C 342,438 328,440 315,432 C 312,425 315,418 318,415 Z"/>
            <path id="r_gwangju" className={getPathClass("r_gwangju")} d="M 128,398 C 140,395 150,398 152,408 C 150,418 138,422 130,418 C 122,412 122,402 128,398 Z"/>
            <path id="r_jeonnam" className={getPathClass("r_jeonnam")} d="M 105,355 L 175,360 L 235,355 L 225,432 L 195,465 C 160,470 120,475 90,455 C 75,430 85,385 105,355 Z"/>
            <path id="r_jeju" className={getPathClass("r_jeju")} d="M 115,505 C 150,500 185,500 195,510 C 190,525 155,535 125,530 C 110,525 110,515 115,505 Z"/>

            <text x="260" y="85" className="map-label">강원</text>
            <text x="175" y="70" className="map-label">경기</text>
            <text x="162" y="125" className="map-label" style={{fontSize: '9px'}}>서울</text>
            <text x="238" y="225" className="map-label">충북</text>
            <text x="142" y="245" className="map-label">충남</text>
            <text x="305" y="240" className="map-label">경북</text>
            <text x="155" y="325" className="map-label">전북</text>
            <text x="270" y="395" className="map-label">경남</text>
            <text x="150" y="440" className="map-label">전남</text>
            <text x="155" y="518" className="map-label">제주</text>

            <g id="markerLayer">
              {dataA.type === "city" && <circle cx={dataA.cx} cy={dataA.cy} className="city-marker marker-a" />}
              {dataB.type === "city" && <circle cx={dataB.cx} cy={dataB.cy} className="city-marker marker-b" />}
            </g>
          </svg>
        </div>
        
        <div className="cards-vertical">
          <div className={`card ${showDensity ? ((dataA.density || 0) > (dataB.density || 0) ? 'correct' : 'wrong') : ''}`} onClick={() => handleChoose('a')}>
            <h2>{currentRound.a || '-'}</h2>
            <p>인구: {dataA.pop ? dataA.pop.toLocaleString() : '-'}명</p>
            <p>면적: {dataA.area ? dataA.area.toLocaleString() : '-'} km²</p>
            <div className="density" style={{color: '#00ffff'}}>
              {showDensity ? `${dataA.density?.toLocaleString()} 명/km²` : '?'}
            </div>
          </div>
          <div className="vs">VS</div>
          <div className={`card card-b ${showDensity ? ((dataB.density || 0) > (dataA.density || 0) ? 'correct' : 'wrong') : ''}`} onClick={() => handleChoose('b')}>
            <h2>{currentRound.b || '-'}</h2>
            <p>인구: {dataB.pop ? dataB.pop.toLocaleString() : '-'}명</p>
            <p>면적: {dataB.area ? dataB.area.toLocaleString() : '-'} km²</p>
            <div className="density" style={{color: '#ff00c8'}}>
              {showDensity ? `${dataB.density?.toLocaleString()} 명/km²` : '?'}
            </div>
          </div>
        </div>
      </div>
      
      {lives <= 0 && (
        <div className="game-over-box">
          <div style={{fontSize: '32px', color: '#ff00c8', fontWeight: 'bold', marginBottom: '10px'}}>GAME OVER</div>
          <div style={{fontSize: '20px', marginBottom: '15px'}}>
            최종 점수: {score} 점<br />
            <span style={{color: '#ffff00'}}>최고 점수: {highScore} 점</span>
          </div>
          <button onClick={handleRestart}>다시 시작</button>
        </div>
      )}
    </div>
  );
}
