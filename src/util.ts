export function numberToColor(num: number) {
    switch (num) {
        case 2: return "#0083bb";
        case 4: return "#fc7f40";
        case 8: return "#e6538a";
        case 16: return "#058555";
        case 32: return "#b82bfa";
        case 64: return "#a24e78";
        case 128: return "#b9c508";
        case 256: return "#29b39c";  
        case 512: return "#ff5d5d";  
        case 1024: return "#6a4ff7"; 
        case 2048: return "#ffcc00"; 
        case 4096: return "#2fcbfa"; 
        case 8192: return "#e600ac"; 
        case 16384: return "#d60000ff"; 
        case 32768: return "#0083bb";
        case 65536: return "#fc7f40";
        default: return "black";
    }
}

export function delay(milliseconds: number) {
    return new Promise(resolve => setTimeout(resolve, milliseconds));
}