function [A, C] = RODA_elipsoide_minimo(P, tol)
%RODA_ELIPSOIDE_MINIMO  Elipse de area minima que envuelve N puntos 2-D (Khachiyan).
%   [A, C] = RODA_ELIPSOIDE_MINIMO(P, TOL)  con P = matriz 2xN de puntos.
%   A = matriz de la elipse ((x-C)' * A * (x-C) <= 1), C = centro.
%   Basado en Moshtagh, "Minimum volume enclosing ellipsoids".
%   Origen: features/min_enclosing_ellipsoid.m (misma formula; se agrega un
%   tope de 1e5 iteraciones solo para evitar bucles infinitos con datos degenerados).
    d = size(P, 1);
    N = size(P, 2);
    Q = [P; ones(1, N)];
    err = 1;
    u = (1 / N) * ones(N, 1);
    it = 0;
    while err > tol && it < 1e5
        X = Q * diag(u) * Q';
        M = diag(Q' * inv(X) * Q);
        [maximo, j] = max(M);
        step_size = (maximo - d - 1) / ((d + 1) * (maximo - 1));
        new_u = (1 - step_size) * u;
        new_u(j) = new_u(j) + step_size;
        err = norm(new_u - u);
        u = new_u;
        it = it + 1;
    end
    U = diag(u);
    A = (1 / d) * inv(P * U * P' - (P * u) * (P * u)');
    C = P * u;
end
