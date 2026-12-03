function T = RODA_simplificar(varargin)
%RODA_SIMPLIFICAR  Quita puntos a menos de TOL cm del ultimo punto conservado.
%   T = RODA_SIMPLIFICAR(ENTRADA, 'Tolerancia', tol)  (defecto 0 = no quita nada)
%   Devuelve la matriz Nx3 [T X Y] simplificada.
%   Origen: trajectory_simplify_impl.m (traj.simplify)
    [pts, ~, op] = RODA_cargar_datos(varargin{:});
    lmin = RODA_opcion(op, 'Tolerancia', 0);
    if isempty(pts)
        T = pts;
        return;
    end
    T = pts(1, :);
    prev = pts(1, :);
    for i = 2:size(pts, 1)
        pt = pts(i, :);
        if norm(prev(:, 2:3) - pt(:, 2:3)) >= lmin
            T = [T; pt]; %#ok<AGROW>
            prev = pt;
        end
    end
end
