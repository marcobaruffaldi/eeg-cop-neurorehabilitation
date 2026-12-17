function [xhfd, lnk, lnLk] = hfd(x, kmax)
% Function hfd: Computes the Higuchi Fractal Dimension (HFD) of a signal
%
% INPUT:
% x     : (colonna o riga) vettore di lunghezza N
% kmax  : valore massimo di k (se non specificato, default = 5)
%
% OUTPUT:
% xhfd  : Dimensione frattale di Higuchi per x
% lnk   : Logaritmo di k utilizzato per il fit lineare
% lnLk  : Logaritmo della lunghezza media della curva per ciascun k

    % Se kmax non è fornito o è vuoto, usa il valore di default
    if ~exist('kmax', 'var') || isempty(kmax)
        kmax = 5;
    end
    
    N = length(x);  % Lunghezza del segnale
    Lmk = zeros(kmax, kmax);  % Inizializzazione matrice Lmk
    
    % Calcolo della lunghezza della curva per ogni valore di k
    for k = 1:kmax
        for m = 1:k
            Lmki = 0;
            for i = 1:fix((N - m) / k)
                Lmki = Lmki + abs(x(m + i * k) - x(m + (i - 1) * k));
            end
            Ng = (N - m) / (fix((N - m) / k) * k);
            Lmk(m, k) = (Lmki * Ng) / k;
        end
    end
    
    % Media delle lunghezze su m per ogni k
    Lk = zeros(1, kmax);
    for k = 1:kmax
        Lk(1, k) = sum(Lmk(1:k, k)) / k;
    end
    
    % Logaritmo dei valori per il fit lineare
    lnLk = log(Lk);
    lnk = log(1 ./ [1:kmax]);
    
    % Adattamento lineare (retta di regressione)
    b = polyfit(lnk, lnLk, 1);
    
    % La dimensione frattale di Higuchi è la pendenza della retta di regressione
    xhfd = b(1);

end